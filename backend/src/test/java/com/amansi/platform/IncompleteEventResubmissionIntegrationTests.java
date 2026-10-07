package com.amansi.platform;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.testsupport.DispatchScenario;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.test.context.ActiveProfiles;

import java.time.OffsetDateTime;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@ActiveProfiles("test")
class IncompleteEventResubmissionIntegrationTests extends PostgresRedisIntegrationTest {

    private static final String EARNINGS_LISTENER =
        "com.amansi.paymentscommission.application.DeliveryCompletedListener.on(com.amansi.deliverydispatch.application.DeliveryCompleted)";

    @Autowired IncompleteEventResubmissionJob job;
    @Autowired JdbcTemplate jdbc;
    @Autowired DriverAccountRepository accounts;

    UUID driverId;
    UUID deliveryTaskId;

    @BeforeEach
    void setUp() {
        var seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        jdbc.update("delete from event_publication");
        driverId = new DispatchScenario(accounts, seed).approvedDriver();
        deliveryTaskId = UUID.randomUUID();
    }

    private void leaveIncomplete(OffsetDateTime publishedAt) {
        var event = """
            {"deliveryTaskId":"%s","driverId":"%s","orderReference":"AMS-STUCK001",\
            "earning":{"amountMinorUnits":1850,"currency":"XOF","zero":false},"completedAt":"2026-10-07T12:00:00Z"}"""
            .formatted(deliveryTaskId, driverId);
        jdbc.update("""
            insert into event_publication
                (id, listener_id, event_type, serialized_event, publication_date, completion_attempts, status)
            values (?, ?, 'com.amansi.deliverydispatch.application.DeliveryCompleted', ?, ?, 0, 'FAILED')
            """, UUID.randomUUID(), EARNINGS_LISTENER, event, publishedAt);
    }

    private int earningsOfTheTask() {
        return jdbc.queryForObject(
            "select count(*) from paymentscommission.driver_earning where delivery_task_id = ?", Integer.class, deliveryTaskId);
    }

    private void awaitEarning() throws InterruptedException {
        for (var attempt = 0; attempt < 100 && earningsOfTheTask() == 0; attempt++) {
            Thread.sleep(100);
        }
    }

    @Test
    void anEventLeftIncompleteByAFailureIsDeliveredAgainSoTheRiderIsStillPaid() throws Exception {
        leaveIncomplete(OffsetDateTime.now().minusMinutes(10));
        assertThat(earningsOfTheTask()).isZero();

        job.resubmit();
        awaitEarning();

        assertThat(earningsOfTheTask()).isEqualTo(1);
    }

    @Test
    void anEventThatIsStillFreshIsLeftAloneInCaseItIsBeingProcessed() throws Exception {
        leaveIncomplete(OffsetDateTime.now());

        job.resubmit();
        Thread.sleep(500);

        assertThat(earningsOfTheTask()).isZero();
    }
}
