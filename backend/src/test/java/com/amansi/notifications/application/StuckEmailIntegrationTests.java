package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import com.amansi.testsupport.StuckEmailSender;
import com.amansi.testsupport.StuckEmailSenderConfiguration;
import com.amansi.vendormanagement.application.VendorApplicationApproved;
import com.amansi.vendormanagement.application.VendorBusinessSuspended;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.annotation.Import;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Duration;
import java.util.UUID;
import java.util.stream.IntStream;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;

@SpringBootTest
@Import(StuckEmailSenderConfiguration.class)
class StuckEmailIntegrationTests extends PostgresRedisIntegrationTest {

    private static final int WAITING_EMAILS = 20;

    @Autowired
    ApplicationEventPublisher events;

    @Autowired
    TransactionTemplate transactions;

    @Autowired
    JdbcTemplate jdbc;

    @Autowired
    StuckEmailSender emails;

    @AfterEach
    void letTheMailServerAnswer() {
        emails.answer();
    }

    private void publish(Object event) {
        transactions.executeWithoutResult(status -> events.publishEvent(event));
    }

    private Integer notificationsOf(UUID businessId, NotificationType type) {
        return jdbc.queryForObject(
            "select count(*) from notifications.notification where recipient_id = ? and type = ?",
            Integer.class, businessId, type.name());
    }

    @Test
    void aMailServerThatDoesNotAnswerNeverHoldsUpTheNotificationsAndTheEmailsStillLeaveOnceItDoes() {
        IntStream.range(0, WAITING_EMAILS).forEach(number ->
            publish(new VendorApplicationApproved(UUID.randomUUID(), "Chez Fatou", "owner" + number + "@example.com")));
        var businessId = UUID.randomUUID();

        publish(new VendorBusinessSuspended(businessId, "Chez Awa", "awa@example.com", "Hygiene"));

        await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            assertThat(notificationsOf(businessId, NotificationType.BUSINESS_SUSPENDED)).isEqualTo(1));
        assertThat(emails.sent()).isZero();

        emails.answer();
        await().atMost(Duration.ofSeconds(10)).untilAsserted(() ->
            assertThat(emails.sent()).isEqualTo(WAITING_EMAILS + 1));
    }
}
