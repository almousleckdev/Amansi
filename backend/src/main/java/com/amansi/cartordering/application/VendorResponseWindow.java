package com.amansi.cartordering.application;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;

import java.time.Duration;

@Component
public class VendorResponseWindow {

    private final Duration duration;

    public VendorResponseWindow(@Value("${amansi.orders.vendor-response-minutes:15}") long minutes) {
        if (minutes < 1) {
            throw new IllegalArgumentException("the vendor response window must be at least one minute");
        }
        this.duration = Duration.ofMinutes(minutes);
    }

    public Duration duration() {
        return duration;
    }
}
