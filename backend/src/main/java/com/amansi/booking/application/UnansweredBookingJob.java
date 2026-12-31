package com.amansi.booking.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class UnansweredBookingJob {

    private static final Logger LOG = LoggerFactory.getLogger(UnansweredBookingJob.class);

    private final UnansweredBookingService unanswered;

    UnansweredBookingJob(UnansweredBookingService unanswered) {
        this.unanswered = unanswered;
    }

    @Scheduled(fixedDelayString = "${amansi.booking.unanswered-scan-interval:PT1M}")
    void runOnce() {
        try {
            unanswered.followUp();
        } catch (RuntimeException exception) {
            LOG.warn("following up unanswered bookings failed", exception);
        }
    }
}
