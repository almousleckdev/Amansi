package com.amansi.deliverydispatch.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class DispatchJob {

    private static final Logger log = LoggerFactory.getLogger(DispatchJob.class);

    private final DispatchService dispatch;
    private final DriverPresenceService presence;

    public DispatchJob(DispatchService dispatch, DriverPresenceService presence) {
        this.dispatch = dispatch;
        this.presence = presence;
    }

    @Scheduled(fixedDelayString = "${amansi.dispatch.scan-interval:PT5S}")
    public void runOnce() {
        dispatch.expireOffers();
        presence.closeLapsedSessions();
        for (var taskId : dispatch.unassignedTaskIds()) {
            try {
                dispatch.dispatch(taskId);
            } catch (RuntimeException exception) {
                log.warn("dispatching delivery task {} failed", taskId, exception);
            }
        }
    }
}
