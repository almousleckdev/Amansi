package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;

@Service
public class OrderExpiryService {

    private final OrderSystemRepository system;
    private final Clock clock;
    private final Duration window;

    public OrderExpiryService(
            OrderSystemRepository system, Clock clock,
            @Value("${amansi.orders.payment-expiry-minutes:15}") long expiryMinutes) {
        this.system = system;
        this.clock = clock;
        this.window = Duration.ofMinutes(expiryMinutes);
    }

    public int expireUnpaid() {
        var now = clock.instant();
        return system.expireUnpaid(now.minus(window), now);
    }
}
