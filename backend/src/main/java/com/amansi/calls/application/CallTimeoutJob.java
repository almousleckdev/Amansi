package com.amansi.calls.application;

import com.amansi.calls.domain.CallRepository;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

import java.time.Clock;

@Component
class CallTimeoutJob {

    private static final Logger log = LoggerFactory.getLogger(CallTimeoutJob.class);
    private static final int BATCH = 100;

    private final CallRepository calls;
    private final CallExpiryService expiry;
    private final Clock clock;

    CallTimeoutJob(CallRepository calls, CallExpiryService expiry, Clock clock) {
        this.calls = calls;
        this.expiry = expiry;
        this.clock = clock;
    }

    @Scheduled(scheduler = "callScheduler", fixedDelayString = "${amansi.calls.scan-interval:PT1S}")
    void runOnce() {
        for (var callId : calls.dueIds(clock.instant(), BATCH)) {
            try {
                expiry.expire(callId);
            } catch (RuntimeException exception) {
                log.warn("ending call {} at its deadline failed", callId, exception);
            }
        }
    }
}
