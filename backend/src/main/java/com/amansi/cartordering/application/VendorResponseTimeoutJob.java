package com.amansi.cartordering.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class VendorResponseTimeoutJob {

    private final VendorResponseTimeoutService service;

    public VendorResponseTimeoutJob(VendorResponseTimeoutService service) {
        this.service = service;
    }

    @Scheduled(fixedDelayString = "${amansi.orders.vendor-response-scan-interval:PT30S}")
    public void runOnce() {
        service.cancelUnanswered();
    }
}
