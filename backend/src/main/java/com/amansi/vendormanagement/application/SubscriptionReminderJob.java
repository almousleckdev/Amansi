package com.amansi.vendormanagement.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class SubscriptionReminderJob {

    private static final Logger LOG = LoggerFactory.getLogger(SubscriptionReminderJob.class);

    private final SubscriptionReminderService reminders;

    public SubscriptionReminderJob(SubscriptionReminderService reminders) {
        this.reminders = reminders;
    }

    @Scheduled(fixedDelayString = "${amansi.subscription.reminder-interval:PT10M}")
    public void runOnce() {
        try {
            reminders.remind();
        } catch (RuntimeException exception) {
            LOG.warn("reminding the restaurants of their subscription failed", exception);
        }
    }
}
