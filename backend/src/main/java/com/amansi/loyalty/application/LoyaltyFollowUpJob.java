package com.amansi.loyalty.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class LoyaltyFollowUpJob {

    private static final Logger LOG = LoggerFactory.getLogger(LoyaltyFollowUpJob.class);

    private final LoyaltyFollowUpService loyalty;

    LoyaltyFollowUpJob(LoyaltyFollowUpService loyalty) {
        this.loyalty = loyalty;
    }

    @Scheduled(cron = "${amansi.loyalty.follow-up-cron:0 */10 9-19 * * *}", zone = "Africa/Bamako")
    void runOnce() {
        try {
            loyalty.followUp();
        } catch (RuntimeException exception) {
            LOG.warn("following up loyalty cards failed", exception);
        }
    }
}
