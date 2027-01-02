package com.amansi.reviews.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class VisitReviewRequestJob {

    private static final Logger LOG = LoggerFactory.getLogger(VisitReviewRequestJob.class);

    private final VisitReviewRequestService requests;

    VisitReviewRequestJob(VisitReviewRequestService requests) {
        this.requests = requests;
    }

    @Scheduled(fixedDelayString = "${amansi.reviews.request-scan-interval:PT1M}")
    void runOnce() {
        try {
            requests.ask();
        } catch (RuntimeException exception) {
            LOG.warn("asking for visit reviews failed", exception);
        }
    }
}
