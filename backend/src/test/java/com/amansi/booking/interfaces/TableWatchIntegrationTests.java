package com.amansi.booking.interfaces;

import com.amansi.booking.application.TableWatchScanService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasSize;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(MutableClockConfiguration.class)
class TableWatchIntegrationTests extends PostgresRedisIntegrationTest {

    private static final Instant NOON =
        MutableClockConfiguration.START.truncatedTo(ChronoUnit.DAYS).plus(Duration.ofHours(12));
    private static final Instant EIGHT_PM_TOMORROW = NOON.plus(Duration.ofHours(32));

    @Autowired MockMvc mockMvc;
    @Autowired TokenService tokenService;
    @Autowired TableWatchScanService scans;
    @Autowired AccountNotificationService notifications;
    @Autowired MutableClock clock;

    private StorefrontSeed seed;
    private UUID business;
    private UUID location;
    private UUID booking;
    private String owner;
    private UUID awaId;
    private String awa;
    private AccountInbox inbox;

    @BeforeEach
    void theOnlyTableIsTakenTomorrowEvening() throws Exception {
        goTo(NOON);
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        business = seed.business("Chez Fatou", "ACTIVE");
        location = seed.location(business, "Badalabougou", 12.6392, -8.0029, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "23:00");
        owner = token(seed.staffAccount(business, "OWNER"), ActorType.VENDOR_STAFF);
        awaId = seed.customer("Awa Traore");
        awa = token(awaId, ActorType.CUSTOMER);
        inbox = new AccountInbox(notifications, awaId);
        send(post("/api/v1/vendor/locations/" + location + "/tables/start"), owner,
            "{\"tablesOfTwo\":0,\"tablesOfFour\":1,\"tablesOfEight\":0}").andExpect(status().isCreated());
        booking = taken(EIGHT_PM_TOMORROW);
    }

    @Test
    void aCancelledBookingTellsTheCustomerWhoWaitsOnce() throws Exception {
        watch(awa, 4, "19:30", "20:30").andExpect(status().isCreated())
            .andExpect(jsonPath("$.businessName").value("Chez Fatou")).andExpect(jsonPath("$.openingAt").doesNotExist());
        scans.scan();
        assertThat(inbox.typesAfterAPause()).isEmpty();

        cancelByTheRestaurant(booking);
        scans.scan();
        scans.scan();

        assertThat(inbox.whenAtLeast(1)).singleElement().satisfies(told -> {
            assertThat(told.type()).isEqualTo(NotificationType.TABLE_OPENED);
            assertThat(told.params()).containsEntry("locationId", location.toString()).containsEntry("partySize", "4")
                .containsEntry("startsAt", EIGHT_PM_TOMORROW.minus(Duration.ofMinutes(30)).toString());
        });
        assertThat(inbox.typesAfterAPause()).hasSize(1);
        watches(awa).andExpect(jsonPath("$[0].openingAt").exists());
    }

    @Test
    void aTableTakenThenOpenedAgainTellsAgainAndThreeTimesAtMost() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        for (var opening = 1; opening <= 4; opening++) {
            cancelByTheRestaurant(booking);
            scans.scan();
            booking = taken(EIGHT_PM_TOMORROW);
            scans.scan();
        }

        assertThat(inbox.whenAtLeast(3)).hasSize(3);
        assertThat(inbox.typesAfterAPause()).hasSize(3);
    }

    @Test
    void everyoneWhoWaitsIsTold() throws Exception {
        var moussaId = seed.customer("Moussa Keita");
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        watch(token(moussaId, ActorType.CUSTOMER), 2, "20:00", "20:00").andExpect(status().isCreated());

        cancelByTheRestaurant(booking);
        scans.scan();

        assertThat(inbox.whenAtLeast(1)).hasSize(1);
        assertThat(new AccountInbox(notifications, moussaId).whenAtLeast(1)).hasSize(1);
    }

    @Test
    void nobodyIsToldAtNight() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        goTo(NOON.plus(Duration.ofHours(10)));
        cancelByTheRestaurant(booking);
        scans.scan();
        assertThat(inbox.typesAfterAPause()).isEmpty();

        goTo(NOON.plus(Duration.ofHours(20)));
        scans.scan();

        assertThat(inbox.whenAtLeast(1)).hasSize(1);
    }

    @Test
    void nobodyIsToldOnceItIsTooLateToBook() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        goTo(EIGHT_PM_TOMORROW.minus(Duration.ofMinutes(119)));
        cancelByTheRestaurant(booking);

        scans.scan();

        assertThat(inbox.typesAfterAPause()).isEmpty();
    }

    @Test
    void twoServersTellOnce() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        cancelByTheRestaurant(booking);

        CompletableFuture.allOf(CompletableFuture.runAsync(scans::scan), CompletableFuture.runAsync(scans::scan)).join();
        scans.scan();

        assertThat(inbox.whenAtLeast(1)).hasSize(1);
        assertThat(inbox.typesAfterAPause()).hasSize(1);
    }

    @Test
    void aFreeTableIsBookedNotWaitedFor() throws Exception {
        watch(awa, 4, "12:00", "20:00").andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_TABLE_IS_FREE"));
    }

    @Test
    void aClosedHourAndAGroupTooLargeAreRefused() throws Exception {
        watch(awa, 4, "02:00", "03:00").andExpect(jsonPath("$.code").value("BOOKING_CLOSED"));
        watch(awa, 21, "20:00", "20:00").andExpect(jsonPath("$.code").value("BOOKING_PARTY_SIZE"));
        watch(awa, 4, "20:00", "19:00").andExpect(status().isBadRequest());
    }

    @Test
    void bookingThatDayEndsTheRequest() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        send(post("/api/v1/customer/bookings"), awa, """
            {"locationId":"%s","date":"%s","time":"12:00","partySize":4,"occasion":"LUNCH","contactPhone":"+22370000001","items":[]}
            """.formatted(location, tomorrow())).andExpect(status().isCreated());

        watches(awa).andExpect(jsonPath("$", empty()));
    }

    @Test
    void askingAgainForTheSameDayChangesTheRequestAndFiveIsTheMost() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        watch(awa, 3, "19:30", "20:00").andExpect(status().isCreated());
        watches(awa).andExpect(jsonPath("$", hasSize(1))).andExpect(jsonPath("$[0].partySize").value(3));
        for (var day = 2; day <= 5; day++) {
            taken(EIGHT_PM_TOMORROW.plus(Duration.ofDays(day)));
            watch(awa, day, 4, "20:00", "20:00").andExpect(status().isCreated());
        }
        taken(EIGHT_PM_TOMORROW.plus(Duration.ofDays(6)));

        watch(awa, 6, 4, "20:00", "20:00").andExpect(status().isUnprocessableContent())
            .andExpect(jsonPath("$.code").value("BOOKING_TOO_MANY_WATCHES"));
    }

    @Test
    void aCustomerNeverReadsOrStopsTheRequestOfSomeoneElse() throws Exception {
        var id = JsonPath.<String>read(
            watch(awa, 4, "20:00", "20:00").andReturn().getResponse().getContentAsString(), "$.id");
        var moussa = token(seed.customer("Moussa Keita"), ActorType.CUSTOMER);

        watches(moussa).andExpect(jsonPath("$", empty()));
        mockMvc.perform(delete("/api/v1/customer/table-watches/" + id).header("Authorization", moussa))
            .andExpect(status().isNotFound());
        mockMvc.perform(delete("/api/v1/customer/table-watches/" + id).header("Authorization", awa))
            .andExpect(status().isNoContent());
        watches(awa).andExpect(jsonPath("$", empty()));
    }

    @Test
    void theRestaurantSeesHowManyWaitAndNeverWho() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());

        mockMvc.perform(get("/api/v1/vendor/bookings/agenda").param("locationId", location.toString())
                .param("date", tomorrow()).header("Authorization", owner))
            .andExpect(jsonPath("$.waiting").value(1)).andExpect(jsonPath("$.bookings", hasSize(1)));
    }

    @Test
    void aClosedDayOpensNoTable() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());
        send(put("/api/v1/vendor/locations/" + location + "/booking-settings"), owner, """
            {"acceptsBookings":false,"visitMinutes":120,"minNoticeHours":2,"largestParty":20,"closedDays":[]}
            """).andExpect(status().isOk());
        cancelByTheRestaurant(booking);

        scans.scan();

        assertThat(inbox.typesAfterAPause()).isEmpty();
    }

    @Test
    void aPastDayIsForgotten() throws Exception {
        watch(awa, 4, "20:00", "20:00").andExpect(status().isCreated());

        goTo(NOON.plus(Duration.ofDays(2)));
        scans.scan();

        assertThat(seed.count("booking.table_watch")).isZero();
    }

    private UUID taken(Instant startsAt) throws Exception {
        var id = seed.booking(UUID.randomUUID(), business, location, startsAt, 4, "PENDING");
        send(post("/api/v1/vendor/bookings/" + id + "/accept"), owner, "").andExpect(status().isOk());
        return id;
    }

    private void cancelByTheRestaurant(UUID id) throws Exception {
        send(post("/api/v1/vendor/bookings/" + id + "/cancel"), owner, "{\"reason\":\"Cuisine en panne\"}")
            .andExpect(status().isOk());
    }

    private ResultActions watch(String customer, int people, String from, String until) throws Exception {
        return watch(customer, 0, people, from, until);
    }

    private ResultActions watch(String customer, int daysLater, int people, String from, String until) throws Exception {
        return send(post("/api/v1/customer/table-watches"), customer, """
            {"locationId":"%s","date":"%s","partySize":%d,"from":"%s","until":"%s"}
            """.formatted(location, LocalDate.parse(tomorrow()).plusDays(daysLater), people, from, until));
    }

    private ResultActions watches(String customer) throws Exception {
        return mockMvc.perform(get("/api/v1/customer/table-watches").header("Authorization", customer));
    }

    private static String tomorrow() {
        return NOON.atZone(ZoneOffset.UTC).toLocalDate().plusDays(1).toString();
    }

    private void goTo(Instant moment) {
        clock.advance(Duration.between(clock.instant(), moment));
    }

    private String token(UUID account, ActorType type) {
        return "Bearer " + tokenService.issueAccessToken(account, type, TokenPurpose.ACCESS, Duration.ofDays(30));
    }

    private ResultActions send(MockHttpServletRequestBuilder request, String token, String body) throws Exception {
        return mockMvc.perform(request.header("Authorization", token).contentType(MediaType.APPLICATION_JSON).content(body));
    }
}
