package com.amansi.notifications.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class OrderRingJob {

    private final OrderRingService rings;

    OrderRingJob(OrderRingService rings) {
        this.rings = rings;
    }

    @Scheduled(fixedDelayString = "${amansi.orders.ring-scan-interval:PT10S}")
    void runOnce() {
        rings.ringAgain();
    }
}
