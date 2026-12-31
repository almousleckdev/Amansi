package com.amansi.notifications.application;

import com.amansi.booking.application.BookingReminderService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SentPush;
import com.amansi.testsupport.SharedContainers;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.function.BooleanSupplier;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import({MutableClockConfiguration.class, RecordingPushSenderConfiguration.class})
class BookingReminderIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant EIGHT_PM =
        MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(44));
    private static final Instant ACCEPTED = EIGHT_PM.minus(Duration.ofDays(3));
    private static final String CARD = "/api/v1/customer/booking-progress";
    private static final int WAIT = 10_000;

    @Autowired MockMvc mockMvc;
    @Autowired BookingReminderService reminders;
    @Autowired AccountNotificationService notifications;
    @Autowired RecordingPushSender phones;
    @Autowired TokenService tokenService;
    @Autowired MutableClock clock;
    @MockitoBean IphoneActivityPush iphones;

    private StorefrontSeed seed;
    private UUID customerId;
    private UUID business;
    private UUID location;
    private UUID booking;
    private String customer;
    private String owner;
    private AccountInbox customerInbox;
    private AccountInbox restaurantInbox;

    @BeforeEach
    void anAcceptedBookingTomorrowEvening() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        phones.reset();
        goTo(-2 * 24 * 60);
        business = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(business, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "23:00");
        owner = bearer(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        customerId = UUID.randomUUID();
        customer = bearer(customerId, ActorType.CUSTOMER);
        customerInbox = new AccountInbox(notifications, customerId);
        restaurantInbox = new AccountInbox(notifications, business);
        booking = accepted(customerId, ACCEPTED);
        when(iphones.start(any(), any())).thenReturn(PushOutcome.DELIVERED);
        when(iphones.update(any(), any(), anyBoolean())).thenReturn(PushOutcome.DELIVERED);
    }

    @Test
    void theEveningBeforeAsksOnceWhetherTheCustomerComes() {
        remindAt(-26 * 60 - 1);
        remindAt(-26 * 60);
        remindAt(-25 * 60);

        assertThat(customerInbox.whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.BOOKING_TOMORROW);
            assertThat(notification.params())
                .containsEntry("bookingId", booking.toString()).containsEntry("businessName", "Seeded Restaurant");
        });
        assertThat(customerInbox.typesAfterAPause()).hasSize(1);
    }

    @Test
    void aBookingAcceptedLateGetsNoMessageTheEveningBefore() {
        seed.bookingAcceptedAt(booking, EIGHT_PM.minus(Duration.ofHours(23)));

        remindAt(-22 * 60 - 30);
        remindAt(-26 * 60);

        assertThat(customerInbox.typesAfterAPause()).isEmpty();
    }

    @Test
    void theCardFollowsTheBookingUntilHalfAnHourAfterTheTime() throws Exception {
        registerPhone("ANDROID");
        remindAt(-121);
        remindAt(-120);
        remindAt(-119);
        remindAt(-30);
        remindAt(0);
        remindAt(30);

        var cards = cardsWhen(4);
        assertThat(cards).extracting(card -> card.message().data().get("stage"))
            .containsExactly("TABLE_SOON", "TIME_TO_LEAVE", "TABLE_READY", "CLOSED");
        assertThat(cards).extracting(card -> card.message().data().get("sound")).containsExactly(null, "true", null, null);
        assertThat(cards.getFirst().message()).satisfies(message -> {
            assertThat(message.kind()).isEqualTo(PushAlertKind.SILENT);
            assertThat(message.data())
                .containsEntry("type", "BOOKING_PROGRESS").containsEntry("bookingId", booking.toString())
                .containsEntry("headline", "Votre table chez Seeded Restaurant").containsEntry("detail", "20:00 · 4 personnes")
                .containsEntry("countdownTo", Long.toString(EIGHT_PM.toEpochMilli()))
                .doesNotContainKey("orderId");
            assertThat(message.data().values()).noneMatch(value -> value.contains("+223") || value.contains("DINNER"));
        });
    }

    @Test
    void anArrivedCustomerNoLongerSeesTheCard() throws Exception {
        registerPhone("ANDROID");
        remindAt(-10);
        cardsWhen(1);

        send(post("/api/v1/vendor/bookings/" + booking + "/arrived"), owner, "").andExpect(status().isOk());
        assertThat(cardsWhen(2).getLast().message().data()).containsEntry("stage", "CLOSED");
        remindAt(0);
        remindAt(15);

        assertThat(cardsAfterAPause()).hasSize(2);
        assertThat(restaurantInbox.typesAfterAPause()).doesNotContain(NotificationType.BOOKING_ATTENDANCE_DUE);
    }

    @Test
    void aCancelledBookingClosesTheCardAndStopsTheReminders() throws Exception {
        registerPhone("ANDROID");
        remindAt(-60);
        cardsWhen(1);

        send(post("/api/v1/customer/bookings/" + booking + "/cancel"), customer, "{\"reason\":\"Un imprévu\"}")
            .andExpect(status().isOk());

        assertThat(cardsWhen(2).getLast().message().data()).containsEntry("stage", "CLOSED");
        remindAt(-30);
        assertThat(cardsAfterAPause()).hasSize(2);
    }

    @Test
    void aBookingMovedToAnotherTimeIsRemindedAgain() {
        remindAt(-60);
        assertThat(restaurantInbox.whenAtLeast(1)).hasSize(1);
        seed.moveBooking(booking, EIGHT_PM.plus(Duration.ofHours(1)));

        remindAt(0);

        assertThat(restaurantInbox.whenAtLeast(2)).extracting(notification -> notification.type())
            .containsOnly(NotificationType.BOOKING_IN_ONE_HOUR);
    }

    @Test
    void twoServersSendEachReminderOnce() {
        goTo(-60);
        CompletableFuture.allOf(
            CompletableFuture.runAsync(reminders::remind), CompletableFuture.runAsync(reminders::remind)).join();

        assertThat(restaurantInbox.whenAtLeast(1)).hasSize(1);
        assertThat(restaurantInbox.typesAfterAPause()).containsExactly(NotificationType.BOOKING_IN_ONE_HOUR);
    }

    @Test
    void theRestaurantIsRemindedForItsOwnBookingsToo() throws Exception {
        remindAt(-12 * 60 - 1);
        assertThat(restaurantInbox.typesAfterAPause()).isEmpty();
        remindAt(-12 * 60);
        remindAt(-11 * 60);
        assertThat(restaurantInbox.whenAtLeast(1)).singleElement().satisfies(summary -> {
            assertThat(summary.type()).isEqualTo(NotificationType.BOOKING_DAY_SUMMARY);
            assertThat(summary.params()).containsEntry("bookings", "1").containsEntry("guests", "4");
        });

        remindAt(-60);
        remindAt(15);

        restaurantInbox.whenAtLeast(3);
        assertThat(restaurantInbox.typesAfterAPause()).containsExactlyInAnyOrder(
            NotificationType.BOOKING_DAY_SUMMARY, NotificationType.BOOKING_IN_ONE_HOUR,
            NotificationType.BOOKING_ATTENDANCE_DUE);
    }

    @Test
    void theCustomerConfirmsAndTheRestaurantIsToldOnce() throws Exception {
        var path = "/api/v1/customer/bookings/" + booking + "/confirm";
        send(post(path), bearer(UUID.randomUUID(), ActorType.CUSTOMER), "").andExpect(status().isNotFound());
        send(post(path), customer, "").andExpect(status().isOk()).andExpect(jsonPath("$.confirmedByCustomer").value(true));
        send(post(path), customer, "").andExpect(status().isOk());

        assertThat(restaurantInbox.whenAtLeast(1)).hasSize(1);
        assertThat(restaurantInbox.typesAfterAPause()).containsExactly(NotificationType.BOOKING_CONFIRMED_BY_CUSTOMER);
        send(get("/api/v1/vendor/bookings?view=UPCOMING"), owner, "")
            .andExpect(jsonPath("$.items[0].confirmedByCustomer").value(true));
        goTo(1);
        send(post(path), customer, "").andExpect(status().is(422));
    }

    @Test
    void aCustomerSwitchesTheRemindersOffAndOn() throws Exception {
        registerPhone("ANDROID");
        goTo(-90);
        send(get(CARD), customer, "").andExpect(jsonPath("$", contains(booking.toString())));
        preference("{}").andExpect(status().isBadRequest());
        preference("{\"enabled\":false}").andExpect(status().isOk()).andExpect(jsonPath("$.enabled").value(false));
        assertThat(cardsWhen(1).getLast().message().data()).containsEntry("stage", "CLOSED");

        remindAt(-30);
        assertThat(cardsAfterAPause()).hasSize(1);
        assertThat(restaurantInbox.whenAtLeast(1)).extracting(notification -> notification.type())
            .containsExactly(NotificationType.BOOKING_IN_ONE_HOUR);

        preference("{\"enabled\":true}").andExpect(jsonPath("$.enabled").value(true));
        assertThat(cardsWhen(2).getLast().message().data()).containsEntry("stage", "TIME_TO_LEAVE");
    }

    @Test
    void anIphoneWithTheCardIsUpdatedAndRingsWhenItIsTimeToLeave() throws Exception {
        registerPhone("IOS");
        goTo(-120);
        send(put(CARD + "/" + booking + "/iphone"), customer, tokenBody()).andExpect(status().isNoContent());

        remindAt(-30);

        verify(iphones, timeout(WAIT)).update(
            eq(token()), argThat(card -> card.stage().name().equals("TIME_TO_LEAVE")), eq(true));
        assertThat(phones.sent()).isEmpty();
    }

    @Test
    void anIphoneThatCannotShowTheCardGetsAnOrdinaryAlert() throws Exception {
        registerPhone("IOS");

        remindAt(-30);

        assertThat(pushesWhen(1, "BOOKING_REMINDER")).singleElement().satisfies(push -> {
            assertThat(push.message().title()).isEqualTo("C'est l'heure de partir");
            assertThat(push.message().kind()).isEqualTo(PushAlertKind.STANDARD);
            assertThat(push.message().data()).containsEntry("bookingId", booking.toString());
        });
    }

    @Test
    void theCardIsOnlyForItsOwnCustomer() throws Exception {
        goTo(-90);
        var other = bearer(UUID.randomUUID(), ActorType.CUSTOMER);
        send(get(CARD + "/" + booking), customer, "").andExpect(status().isOk())
            .andExpect(jsonPath("$.bookingId").value(booking.toString())).andExpect(jsonPath("$.orderId").doesNotExist())
            .andExpect(jsonPath("$.stage").value("TABLE_SOON"))
            .andExpect(jsonPath("$.countdownTo").value(EIGHT_PM.toEpochMilli()));
        send(get(CARD + "/" + booking), other, "").andExpect(status().isNotFound());
        send(get(CARD), other, "").andExpect(jsonPath("$", empty()));
        send(put(CARD + "/" + booking + "/iphone"), other, tokenBody()).andExpect(status().isNotFound());
        mockMvc.perform(get(CARD)).andExpect(status().isUnauthorized());
        send(get(CARD), owner, "").andExpect(status().isUnauthorized());
    }

    private UUID accepted(UUID guest, Instant acceptedAt) {
        var id = seed.booking(guest, business, location, EIGHT_PM, 4, "PENDING");
        seed.bookingAcceptedAt(id, acceptedAt);
        return id;
    }

    private void goTo(int minutesFromStart) {
        clock.advance(Duration.between(clock.instant(), EIGHT_PM.plus(Duration.ofMinutes(minutesFromStart))));
    }

    private void remindAt(int minutesFromStart) {
        var before = phones.sent().size();
        goTo(minutesFromStart);
        reminders.remind();
        pauseWhile(() -> phones.sent().size() == before, 400);
    }

    private List<SentPush> cardsWhen(int count) {
        return pushesWhen(count, "BOOKING_PROGRESS");
    }

    private List<SentPush> cardsAfterAPause() {
        pauseWhile(() -> true, 500);
        return pushes("BOOKING_PROGRESS");
    }

    private List<SentPush> pushesWhen(int count, String type) {
        pauseWhile(() -> pushes(type).size() < count, WAIT);
        return pushes(type);
    }

    private List<SentPush> pushes(String type) {
        return phones.sent().stream().filter(sent -> type.equals(sent.message().data().get("type"))).toList();
    }

    private static void pauseWhile(BooleanSupplier waiting, int millis) {
        var deadline = System.nanoTime() + Duration.ofMillis(millis).toNanos();
        while (waiting.getAsBoolean() && System.nanoTime() < deadline) {
            try {
                Thread.sleep(25);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
    }

    private ResultActions preference(String body) throws Exception {
        return send(put("/api/v1/customer/booking-reminders"), customer, body);
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String authorization, String body) throws Exception {
        return mockMvc.perform(
            request.header("Authorization", authorization).contentType(MediaType.APPLICATION_JSON).content(body));
    }

    private AppleActivityToken token() {
        return new AppleActivityToken(customerId.toString().replace("-", "") + "ab".repeat(20), ApplePushEnvironment.SANDBOX);
    }

    private String tokenBody() {
        return "{\"token\":\"%s\",\"environment\":\"SANDBOX\"}".formatted(token().value());
    }

    private void registerPhone(String platform) throws Exception {
        send(put("/api/v1/customer/devices/push-token"), customer,
            "{\"token\":\"fcm-%s\",\"platform\":\"%s\",\"locale\":\"fr\"}".formatted(UUID.randomUUID(), platform))
            .andExpect(status().isNoContent());
    }

    private String bearer(UUID account, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(account, type, TokenPurpose.ACCESS, Duration.ofDays(5));
    }
}
