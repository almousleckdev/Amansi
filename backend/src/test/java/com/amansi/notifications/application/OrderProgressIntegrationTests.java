package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderProgressed;
import com.amansi.deliverydispatch.application.DispatchService;
import com.amansi.deliverydispatch.application.DriverDeliveryService;
import com.amansi.deliverydispatch.application.DriverPresenceService;
import com.amansi.deliverydispatch.domain.DeliveryStatus;
import com.amansi.deliverydispatch.domain.DeliveryTaskRepository;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.IphoneActivityPush;
import com.amansi.notifications.domain.NotificationAccountDataEraser;
import com.amansi.notifications.domain.OrderProgressStage;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushOutcome;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.DriverFixes;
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
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static com.amansi.testsupport.DispatchScenario.ONE_KM_AWAY;
import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyBoolean;
import static org.mockito.ArgumentMatchers.argThat;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.after;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

@SpringBootTest
@AutoConfigureMockMvc
@ActiveProfiles("test")
@Import(RecordingPushSenderConfiguration.class)
class OrderProgressIntegrationTests extends PostgresRedisIntegrationTest {

    private static final int WAIT = 10_000;
    private static final int QUIET = 700;
    private static final String PROGRESS = "/api/v1/customer/order-progress/";

    @Autowired MockMvc mockMvc;
    @Autowired RecordingPushSender androids;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transaction;
    @Autowired TokenService tokenService;
    @Autowired DispatchService dispatch;
    @Autowired DriverDeliveryService deliveries;
    @Autowired DriverPresenceService presence;
    @Autowired DeliveryTaskRepository tasks;
    @Autowired DriverAccountRepository accounts;
    @Autowired NotificationAccountDataEraser eraser;
    @Autowired JdbcTemplate jdbc;
    @Autowired Clock clock;
    @MockitoBean IphoneActivityPush iphones;

    private StorefrontSeed seed;
    private UUID customerId;
    private String customer;

    @BeforeEach
    void setUp() {
        SharedContainers.flushRedis();
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        androids.reset();
        customerId = UUID.randomUUID();
        customer = bearer(customerId);
        when(iphones.start(any(), any())).thenReturn(PushOutcome.DELIVERED);
        when(iphones.update(any(), any(), anyBoolean())).thenReturn(PushOutcome.DELIVERED);
    }

    @Test
    void anAndroidFollowsTheOrderFromTheKitchenToTheDoor() throws Exception {
        registerPhone("ANDROID", "fr");
        var driverId = new DispatchScenario(accounts, seed).approvedDriver();
        presence.goOnline(driverId, new DriverFixes(() -> clock).at(ONE_KM_AWAY));
        var event = new DispatchScenario(accounts, seed).readyOrder(customerId, Instant.now());

        seed.setOrderStatus(event.orderId(), "PREPARING");
        seed.setOrderAcceptedAt(event.orderId(), Instant.parse("2026-10-20T12:30:00Z"));
        seed.setOrderPreparationMinutes(event.orderId(), 20);
        progressed(event.orderId());
        awaitStage("COOKING");
        assertThat(lastProgress().message()).satisfies(message -> {
            assertThat(message.kind()).isEqualTo(PushAlertKind.SILENT);
            assertThat(message.data())
                .containsEntry("headline", "Le chef de Chez Awa cuisine")
                .containsEntry("detail", "Prête vers 12:50")
                .containsEntry("orderId", event.orderId().toString())
                .containsKeys("updatedAt", "percent");
        });

        seed.setOrderStatus(event.orderId(), "READY_FOR_PICKUP");
        progressed(event.orderId());
        awaitStage("FINDING_RIDER");

        dispatch.createTaskFor(event);
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        awaitStage("RIDER_TO_RESTAURANT");

        var task = tasks.findByOrderId(event.orderId()).orElseThrow();
        deliveries.advance(driverId, task.id(), DeliveryStatus.ASSIGNED);
        deliveries.advance(driverId, task.id(), DeliveryStatus.EN_ROUTE_TO_VENDOR);
        awaitStage("RIDER_AT_RESTAURANT");
        deliveries.advance(driverId, task.id(), DeliveryStatus.ARRIVED_AT_VENDOR);
        awaitStage("RIDER_COMING");
        assertThat(lastProgress().message().data().get("detail")).startsWith("Arrivée estimée ");

        seed.setOrderStatus(event.orderId(), "DELIVERED");
        progressed(event.orderId());
        awaitStage("CLOSED");
        assertThat(androids.sent()).noneSatisfy(
            sent -> assertThat(sent.message().data()).containsValue(task.deliveryCode()));
    }

    @Test
    void aRiderWhoGivesTheDeliveryBackSendsTheCardBackToTheSearch() throws Exception {
        registerPhone("ANDROID", "fr");
        var scenario = new DispatchScenario(accounts, seed);
        var driverId = scenario.approvedDriver();
        presence.goOnline(driverId, new DriverFixes(() -> clock).at(ONE_KM_AWAY));
        var event = scenario.readyOrder(customerId, Instant.now());
        dispatch.createTaskFor(event);
        dispatch.acceptOffer(driverId, deliveries.currentOffer(driverId).orElseThrow().offer().id());
        awaitStage("RIDER_TO_RESTAURANT");

        deliveries.release(driverId, tasks.findByOrderId(event.orderId()).orElseThrow().id(), "flat tyre");

        awaitStage("FINDING_RIDER");
    }

    @Test
    void anIphoneStartsOnceThenIsUpdatedAndEnded() throws Exception {
        registerPhone("IOS", "en");
        var orderId = order("ACCEPTED");
        putToken(PROGRESS + "iphone", "aa").andExpect(status().isNoContent());

        progressed(orderId);
        progressed(orderId);
        verify(iphones, timeout(WAIT)).start(eq(token("aa")), argThat(
            card -> card.title().equals("The chef at Chez Awa is cooking") && card.detail() == null));
        verify(iphones, after(QUIET).never()).update(any(), any(), anyBoolean());

        putToken(PROGRESS + orderId + "/iphone", "bb").andExpect(status().isNoContent());
        verify(iphones).update(eq(token("bb")), argThat(card -> card.stage() == OrderProgressStage.COOKING), eq(false));

        seed.setOrderStatus(orderId, "CANCELLED");
        progressed(orderId);
        verify(iphones, timeout(WAIT)).update(eq(token("bb")), argThat(card -> card.isClosed()), eq(false));
        await(() -> rows("order_activity") == 0);
        verify(iphones).start(any(), any());
    }

    @Test
    void aFailedStartIsTriedAgainAtTheNextStep() throws Exception {
        registerPhone("IOS", "fr");
        putToken(PROGRESS + "iphone", "aa");
        when(iphones.start(any(), any())).thenReturn(PushOutcome.FAILED, PushOutcome.DELIVERED);
        var orderId = order("ACCEPTED");

        progressed(orderId);
        verify(iphones, timeout(WAIT)).start(any(), any());
        await(() -> rows("order_activity") == 0);
        progressed(orderId);

        verify(iphones, timeout(WAIT).times(2)).start(any(), any());
    }

    @Test
    void anotherSignInNeverUpdatesTheOldIphone() throws Exception {
        registerPhone("IOS", "fr");
        var orderId = order("ACCEPTED");
        putToken(PROGRESS + orderId + "/iphone", "bb");
        verify(iphones).update(any(), any(), anyBoolean());

        bearer(customerId);
        progressed(orderId);

        verify(iphones, after(QUIET)).update(any(), any(), anyBoolean());
        verify(iphones, never()).start(any(), any());
    }

    @Test
    void anOrderBeforeTheKitchenShowsNothing() throws Exception {
        registerPhone("ANDROID", "fr");
        var orderId = order("PLACED");

        progressed(orderId);
        Thread.sleep(QUIET);

        assertThat(progressPushes()).isEmpty();
        card(orderId, customer).andExpect(status().isNotFound());
    }

    @Test
    void theAppReadsTheSameCardAndOnlyForItsOwnOrder() throws Exception {
        var orderId = order("PREPARING");

        card(orderId, customer).andExpect(status().isOk())
            .andExpect(jsonPath("$.stage").value("COOKING"))
            .andExpect(jsonPath("$.headline").value("Le chef de Chez Awa cuisine"));
        card(orderId, bearer(UUID.randomUUID())).andExpect(status().isNotFound());
        mockMvc.perform(get(PROGRESS + orderId)).andExpect(status().isUnauthorized());
        customer = bearer(UUID.randomUUID());
        putToken(PROGRESS + orderId + "/iphone", "cc").andExpect(status().isNotFound());
    }

    @Test
    void signingOutAndDeletingTheAccountForgetTheIphone() throws Exception {
        var orderId = order("PREPARING");
        putToken(PROGRESS + "iphone", "aa");
        putToken(PROGRESS + orderId + "/iphone", "bb");
        mockMvc.perform(delete("/api/v1/customer/devices/push-token").header("Authorization", customer))
            .andExpect(status().isNoContent());
        assertThat(rows("order_activity") + rows("activity_device")).isZero();

        putToken(PROGRESS + "iphone", "aa");
        putToken(PROGRESS + orderId + "/iphone", "bb");
        eraser.eraseFor(customerId);
        assertThat(rows("order_activity") + rows("activity_device")).isZero();
    }

    @Test
    void aMalformedTokenIsRefused() throws Exception {
        for (var body : List.of(
            "{}", "{\"token\":\"../../other\",\"environment\":\"SANDBOX\"}",
            "{\"token\":\"%s\"}".formatted("aa".repeat(40)))) {
            mockMvc.perform(put(PROGRESS + "iphone").header("Authorization", customer)
                .contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isBadRequest());
        }
    }

    private UUID order(String orderStatus) {
        var business = seed.business("Le Jardin", "ACTIVE");
        var location = seed.location(business, "Main", 12.6392, -8.0029, "OPEN", 5000);
        return seed.order(customerId, business, location, "AMS-" + UUID.randomUUID().toString().substring(0, 8), orderStatus);
    }

    private void progressed(UUID orderId) {
        transaction.executeWithoutResult(status -> events.publishEvent(new OrderProgressed(orderId)));
    }

    private List<SentPush> progressPushes() {
        return androids.sent().stream().filter(sent -> "ORDER_PROGRESS".equals(sent.message().data().get("type"))).toList();
    }

    private SentPush lastProgress() {
        return progressPushes().getLast();
    }

    private void awaitStage(String stage) {
        await(() -> !progressPushes().isEmpty() && stage.equals(lastProgress().message().data().get("stage")));
    }

    private static void await(BooleanSupplier condition) {
        var deadline = Instant.now().plusMillis(WAIT);
        while (!condition.getAsBoolean() && Instant.now().isBefore(deadline)) {
            try {
                Thread.sleep(50);
            } catch (InterruptedException interrupted) {
                Thread.currentThread().interrupt();
                return;
            }
        }
        assertThat(condition.getAsBoolean()).isTrue();
    }

    private int rows(String table) {
        return jdbc.queryForObject(
            "select count(*) from notifications." + table + " where account_id = ?", Integer.class, customerId);
    }

    private ResultActions card(UUID orderId, String authorization) throws Exception {
        return mockMvc.perform(get(PROGRESS + orderId).header("Authorization", authorization));
    }

    private ResultActions putToken(String path, String pair) throws Exception {
        return mockMvc.perform(put(path).header("Authorization", customer).contentType(MediaType.APPLICATION_JSON)
            .content("{\"token\":\"%s\",\"environment\":\"SANDBOX\"}".formatted(token(pair).value())));
    }

    private AppleActivityToken token(String pair) {
        return new AppleActivityToken(
            customerId.toString().replace("-", "") + pair.repeat(20), ApplePushEnvironment.SANDBOX);
    }

    private void registerPhone(String platform, String locale) throws Exception {
        mockMvc.perform(put("/api/v1/customer/devices/push-token").header("Authorization", customer)
                .contentType(MediaType.APPLICATION_JSON)
                .content("{\"token\":\"fcm-%s\",\"platform\":\"%s\",\"locale\":\"%s\"}".formatted(
                    UUID.randomUUID(), PushPlatform.valueOf(platform), locale)))
            .andExpect(status().isNoContent());
    }

    private String bearer(UUID accountId) {
        return "Bearer " + tokenService.issueAccessToken(
            accountId, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
    }
}
