package com.amansi.booking.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class AddedGuestErasureJob {

    private static final Logger LOG = LoggerFactory.getLogger(AddedGuestErasureJob.class);

    private final AddedGuestErasureService erasure;

    AddedGuestErasureJob(AddedGuestErasureService erasure) {
        this.erasure = erasure;
    }

    @Scheduled(fixedDelayString = "${amansi.booking.guest-erasure-interval:PT1H}")
    void runOnce() {
        try {
            erasure.eraseDue();
        } catch (RuntimeException exception) {
            LOG.warn("erasing the details of guests added by restaurants failed", exception);
        }
    }
}
