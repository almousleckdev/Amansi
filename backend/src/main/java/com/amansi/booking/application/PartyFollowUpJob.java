package com.amansi.booking.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class PartyFollowUpJob {

    private static final Logger LOG = LoggerFactory.getLogger(PartyFollowUpJob.class);

    private final PartyFollowUpService parties;

    PartyFollowUpJob(PartyFollowUpService parties) {
        this.parties = parties;
    }

    @Scheduled(fixedDelayString = "${amansi.booking.party-scan-interval:PT1M}")
    void runOnce() {
        try {
            parties.followUp();
        } catch (RuntimeException exception) {
            LOG.warn("following up party requests failed", exception);
        }
    }
}
