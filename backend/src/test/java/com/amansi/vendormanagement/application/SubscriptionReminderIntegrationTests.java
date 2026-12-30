package com.amansi.vendormanagement.application;

import com.amansi.notifications.application.AccountNotificationService;
import com.amansi.notifications.domain.NotificationType;
import com.amansi.testsupport.MutableClock;
import com.amansi.testsupport.MutableClockConfiguration;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.AccountInbox;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.context.annotation.Import;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

@SpringBootTest
@Import(MutableClockConfiguration.class)
class SubscriptionReminderIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = MutableClockConfiguration.START;

    @Autowired SubscriptionReminderService reminders;
    @Autowired AccountNotificationService notifications;
    @Autowired MutableClock clock;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
        clock.advance(Duration.between(clock.instant(), NOW));
    }

    private UUID restaurantDue(String status, Instant dueAt) {
        var business = seed.business("Chez Awa", status);
        seed.subscription(business, dueAt);
        return business;
    }

    private AccountInbox inboxOf(UUID business) {
        return new AccountInbox(notifications, business);
    }

    @Test
    void aRestaurantIsRemindedOnceThreeDaysBeforeAndOnceWhenThePaymentIsDue() {
        var dueAt = NOW.plus(Duration.ofDays(3));
        var business = restaurantDue("ACTIVE", dueAt);

        reminders.remind();
        reminders.remind();

        assertThat(inboxOf(business).whenAtLeast(1)).singleElement().satisfies(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.SUBSCRIPTION_DUE_SOON);
            assertThat(notification.params()).containsEntry("dueAt", dueAt.toString());
        });

        clock.advance(Duration.ofDays(3));
        reminders.remind();
        reminders.remind();

        assertThat(inboxOf(business).whenAtLeast(2)).anySatisfy(notification -> {
            assertThat(notification.type()).isEqualTo(NotificationType.SUBSCRIPTION_OVERDUE);
            assertThat(notification.params()).containsEntry("suspendedAt", dueAt.plus(Duration.ofDays(3)).toString());
        });
        assertThat(inboxOf(business).typesAfterAPause()).hasSize(2);
    }

    @Test
    void nobodyIsRemindedTooEarlyAfterTheGraceOrWhenAlreadySuspended() {
        var early = restaurantDue("ACTIVE", NOW.plus(Duration.ofDays(4)));
        var lapsed = restaurantDue("ACTIVE", NOW.minus(Duration.ofDays(3)));
        var suspended = restaurantDue("SUSPENDED", NOW.plus(Duration.ofDays(1)));

        reminders.remind();

        assertThat(inboxOf(early).typesAfterAPause()).isEmpty();
        assertThat(inboxOf(lapsed).types()).isEmpty();
        assertThat(inboxOf(suspended).types()).isEmpty();
    }
}
