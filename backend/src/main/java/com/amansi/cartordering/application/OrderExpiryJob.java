package com.amansi.cartordering.application;

import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

@Component
public class OrderExpiryJob {

    private final OrderExpiryService service;

    public OrderExpiryJob(OrderExpiryService service) {
        this.service = service;
    }

    @Scheduled(fixedDelayString = "${amansi.orders.expiry-scan-interval:PT60S}")
    public void runOnce() {
        service.expireUnpaid();
    }
}
