package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderSystemRepository;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class VendorResponseTimeoutService {

    private final OrderSystemRepository system;
    private final VendorResponseWindow window;
    private final Clock clock;

    public VendorResponseTimeoutService(OrderSystemRepository system, VendorResponseWindow window, Clock clock) {
        this.system = system;
        this.window = window;
        this.clock = clock;
    }

    public int cancelUnanswered() {
        var now = clock.instant();
        return system.expireUnansweredPaid(now.minus(window.duration()), now);
    }
}
