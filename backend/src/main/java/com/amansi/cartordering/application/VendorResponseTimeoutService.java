package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import com.amansi.promotions.application.PromotionUsageService;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class VendorResponseTimeoutService {

    private final OrderSystemRepository system;
    private final PromotionUsageService usage;
    private final VendorResponseWindow window;
    private final Clock clock;

    public VendorResponseTimeoutService(
            OrderSystemRepository system, PromotionUsageService usage, VendorResponseWindow window, Clock clock) {
        this.system = system;
        this.usage = usage;
        this.window = window;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        var cancelled = system.expireUnansweredPaid(now.minus(window.duration()), now);
        cancelled.forEach(usage::release);
        return cancelled.size();
    }
}
