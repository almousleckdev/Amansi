package com.amansi.booking.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class BookingReminderJob {

    private static final Logger LOG = LoggerFactory.getLogger(BookingReminderJob.class);

    private final BookingReminderService reminders;

    BookingReminderJob(BookingReminderService reminders) {
        this.reminders = reminders;
    }

    @Scheduled(fixedDelayString = "${amansi.booking.reminder-scan-interval:PT30S}")
    void runOnce() {
        try {
            reminders.remind();
        } catch (RuntimeException exception) {
            LOG.warn("sending booking reminders failed", exception);
        }
    }
}
