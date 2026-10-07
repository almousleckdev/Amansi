package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.promotions.application.PromotionUsageService;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;

@Service
public class OrderExpiryService {

    private final OrderSystemRepository system;
    private final PromotionUsageService usage;
    private final Clock clock;
    private final Duration window;

    public OrderExpiryService(
            OrderSystemRepository system, PromotionUsageService usage, Clock clock,
            @Value("${amansi.orders.payment-expiry-minutes:15}") long expiryMinutes) {
        this.system = system;
        this.usage = usage;
        this.clock = clock;
        this.window = Duration.ofMinutes(expiryMinutes);
    }

    public int expireUnpaid() {
        var now = clock.instant();
        var expired = system.expireUnpaid(now.minus(window), now);
        expired.forEach(usage::release);
        return expired.size();
    }
}
