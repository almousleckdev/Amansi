package com.amansi.notifications.application;

import com.amansi.cartordering.application.OrderPaymentService;
import com.amansi.notifications.domain.DeviceToken;
import com.amansi.notifications.domain.DeviceTokenRepository;
import com.amansi.notifications.domain.NotificationBusinessDataEraser;
import com.amansi.notifications.domain.PushAlertKind;
import com.amansi.notifications.domain.PushPlatform;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.RecordingPushSender;
import com.amansi.testsupport.RecordingPushSenderConfiguration;
import com.amansi.testsupport.SentPush;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.function.BooleanSupplier;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
@Import(RecordingPushSenderConfiguration.class)
class OrderRingIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired OrderPaymentService payments;
    @Autowired OrderRingJob job;
    @Autowired OrderRingService rings;
    @Autowired DeviceTokenRepository devices;
    @Autowired NotificationBusinessDataEraser eraser;
    @Autowired RecordingPushSender sender;
    @Autowired @Qualifier("adminJdbcTemplate") JdbcTemplate jdbc;

    StorefrontSeed seed;
    UUID chezAwa;
    UUID location;

    @BeforeEach
    void setUp() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        sender.reset();
        chezAwa = seed.business("Chez Awa", "ACTIVE");
        location = seed.location(chezAwa, "Awa Hamdallaye", 12.6392, -8.0029, "OPEN", 10000);
        register("phone", PushPlatform.ANDROID, chezAwa);
        register("browser", PushPlatform.WEB, chezAwa);
        register("rival-phone", PushPlatform.IOS, seed.business("Chez Moussa", "ACTIVE"));
    }

    private void register(String token, PushPlatform platform, UUID business) {
        devices.replace(new DeviceToken(UUID.randomUUID(), business, token, platform, "fr", Instant.now()));
    }

    private UUID paidOrder(String reference) {
        var order = seed.order(UUID.randomUUID(), chezAwa, location, reference, "PENDING_PAYMENT");
        payments.markPaid(order);
        waitUntil(() -> sender.sent().size() >= 2);
        return order;
    }

    private void letTheIntervalPass() {
        jdbc.update("update notifications.order_ring set next_ring_at = now() - interval '1 second'");
    }

    private int waitingRings() {
        return jdbc.queryForObject("select count(*) from notifications.order_ring", Integer.class);
    }

    private List<SentPush> ringAgain(int expected) {
        sender.reset();
        job.runOnce();
        if (expected == 0) {
            pause();
            pause();
        }
        waitUntil(() -> sender.sent().size() >= expected);
        return sender.sent();
    }

    private static void waitUntil(BooleanSupplier condition) {
        var deadline = Instant.now().plus(Duration.ofSeconds(10));
        while (!condition.getAsBoolean() && Instant.now().isBefore(deadline)) {
            pause();
        }
    }

    private static void pause() {
        try {
            Thread.sleep(100);
        } catch (InterruptedException interrupted) {
            Thread.currentThread().interrupt();
        }
    }

    @Test
    void aNewOrderRingsAtOnceForTheTimeLeftToAnswerIt() {
        var order = paidOrder("AMS-RING0001");

        assertThat(sender.sent()).extracting(SentPush::token).containsExactlyInAnyOrder("phone", "browser");
        assertThat(sender.sent()).allSatisfy(sent -> {
            assertThat(sent.message().kind()).isEqualTo(PushAlertKind.RINGING);
            assertThat(sent.message().data()).containsEntry("orderId", order.toString());
            assertThat(sent.message().timeToLiveSeconds()).isBetween(880, 900);
        });
    }

    @Test
    void theRingComesBackOnThePhonesEachTimeTheIntervalHasPassed() {
        var order = paidOrder("AMS-RING0002");
        var first = sender.sent().getFirst().message().data().get("notificationId");
        assertThat(ringAgain(0)).isEmpty();

        letTheIntervalPass();
        assertThat(ringAgain(1)).singleElement().satisfies(sent -> {
            assertThat(sent.token()).isEqualTo("phone");
            assertThat(sent.message().kind()).isEqualTo(PushAlertKind.RINGING);
            assertThat(sent.message().data())
                .containsEntry("orderId", order.toString()).containsEntry("notificationId", first);
        });
        assertThat(ringAgain(0)).isEmpty();

        letTheIntervalPass();
        assertThat(ringAgain(1)).hasSize(1);
        assertThat(jdbc.queryForObject("select count(*) from notifications.notification", Integer.class)).isEqualTo(1);
    }

    @ParameterizedTest
    @ValueSource(strings = {"ACCEPTED", "REJECTED", "CANCELLED"})
    void anAnsweredOrderStopsRinging(String status) {
        var order = paidOrder("AMS-RING0003");
        seed.setOrderStatus(order, status);
        letTheIntervalPass();

        assertThat(ringAgain(0)).isEmpty();
        assertThat(waitingRings()).isZero();
    }

    @Test
    void anOrderPastItsAnswerTimeStopsRinging() {
        var order = paidOrder("AMS-RING0004");
        seed.markOrderPaid(order, Instant.now().minus(Duration.ofMinutes(15)));
        letTheIntervalPass();

        assertThat(ringAgain(0)).isEmpty();
        assertThat(waitingRings()).isZero();
    }

    @Test
    void twoServersNeverRingTheSameOrderTwice() throws InterruptedException {
        paidOrder("AMS-RING0005");
        letTheIntervalPass();
        sender.reset();

        var servers = List.of(Thread.ofVirtual().unstarted(rings::ringAgain), Thread.ofVirtual().unstarted(rings::ringAgain));
        servers.forEach(Thread::start);
        for (var server : servers) {
            server.join();
        }
        waitUntil(() -> !sender.sent().isEmpty());
        pause();
        pause();

        assertThat(sender.sent()).hasSize(1);
    }

    @Test
    void closingARestaurantErasesItsRings() {
        paidOrder("AMS-RING0006");
        assertThat(waitingRings()).isEqualTo(1);

        eraser.eraseFor(chezAwa);

        assertThat(waitingRings()).isZero();
    }
}
