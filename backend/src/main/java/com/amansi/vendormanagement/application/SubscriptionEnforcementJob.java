package com.amansi.vendormanagement.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class SubscriptionEnforcementJob {

    private static final Logger log = LoggerFactory.getLogger(SubscriptionEnforcementJob.class);

    private final SubscriptionService subscriptions;

    public SubscriptionEnforcementJob(SubscriptionService subscriptions) {
        this.subscriptions = subscriptions;
    }

    @Scheduled(fixedDelayString = "${amansi.subscription.enforcement-interval:PT1M}")
    public void runOnce() {
        try {
            var suspended = subscriptions.enforce();
            if (suspended > 0) {
                log.info("suspended {} restaurant(s) for an unpaid subscription", suspended);
            }
        } catch (RuntimeException exception) {
            log.warn("enforcing the restaurant subscriptions failed", exception);
        }
    }
}
