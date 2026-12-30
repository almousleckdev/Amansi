package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.SubscriptionPolicy;
import com.amansi.vendormanagement.domain.SubscriptionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;

import java.time.Clock;
import java.time.Duration;

@Service
public class SubscriptionReminderService {

    private final SubscriptionRepository subscriptions;
    private final SubscriptionPolicy policy;
    private final TransactionTemplate transaction;
    private final ApplicationEventPublisher events;
    private final Clock clock;
    private final Duration notice;

    public SubscriptionReminderService(
            SubscriptionRepository subscriptions, SubscriptionPolicy policy,
            @Qualifier("adminTransactionTemplate") TransactionTemplate transaction, ApplicationEventPublisher events,
            Clock clock, @Value("${amansi.subscription.reminder-days:3}") int reminderDays) {
        this.subscriptions = subscriptions;
        this.policy = policy;
        this.transaction = transaction;
        this.events = events;
        this.clock = clock;
        this.notice = Duration.ofDays(reminderDays);
    }

    public void remind() {
        var now = clock.instant();
        transaction.executeWithoutResult(status -> {
            subscriptions.claimDueSoon(now, now.plus(notice)).forEach(reminder ->
                events.publishEvent(new SubscriptionDueSoon(reminder.businessId(), reminder.dueAt())));
            subscriptions.claimOverdue(now, now.minus(policy.grace())).forEach(reminder ->
                events.publishEvent(new SubscriptionOverdue(reminder.businessId(), reminder.dueAt().plus(policy.grace()))));
        });
    }
}
