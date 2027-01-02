package com.amansi.cartordering.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
class TableTimeoutJob {

    private final TableTimeoutService service;

    TableTimeoutJob(TableTimeoutService service) {
        this.service = service;
    }

    @Scheduled(fixedDelayString = "${amansi.orders.vendor-response-scan-interval:PT30S}")
    void runOnce() {
        service.cancelUnanswered();
        service.closeAbandonedPayments();
        service.closeVisitsWithoutOrders();
    }
}
