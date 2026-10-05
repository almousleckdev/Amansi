package com.amansi.deliverydispatch.application;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class DispatchJob {

    private static final Logger log = LoggerFactory.getLogger(DispatchJob.class);

    private final DispatchService dispatch;

    public DispatchJob(DispatchService dispatch) {
        this.dispatch = dispatch;
    }

    @Scheduled(fixedDelayString = "${amansi.dispatch.scan-interval:PT5S}")
    public void runOnce() {
        dispatch.expireOffers();
        for (var taskId : dispatch.unassignedTaskIds()) {
            try {
                dispatch.dispatch(taskId);
            } catch (RuntimeException exception) {
                log.warn("dispatching delivery task {} failed", taskId, exception);
            }
        }
    }
}
