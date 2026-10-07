package com.amansi.platform;

import org.springframework.modulith.events.IncompleteEventPublications;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
public class IncompleteEventResubmissionJob {

    static final Duration MINIMUM_AGE = Duration.ofMinutes(1);

    private final IncompleteEventPublications incompletePublications;

    public IncompleteEventResubmissionJob(IncompleteEventPublications incompletePublications) {
        this.incompletePublications = incompletePublications;
    }

    @Scheduled(fixedDelayString = "${amansi.events.resubmit-interval:PT1M}")
    public void resubmit() {
        incompletePublications.resubmitIncompletePublicationsOlderThan(MINIMUM_AGE);
    }
}
