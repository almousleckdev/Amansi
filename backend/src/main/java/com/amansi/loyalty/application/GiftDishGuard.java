package com.amansi.loyalty.application;

import com.amansi.catalog.application.DishWithdrawalRequested;
import com.amansi.loyalty.domain.LoyaltyProgrammeRepository;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.time.Clock;
import java.util.Map;

@Component
class GiftDishGuard {

    private final LoyaltyProgrammeRepository programmes;
    private final Clock clock;

    GiftDishGuard(LoyaltyProgrammeRepository programmes, Clock clock) {
        this.programmes = programmes;
        this.clock = clock;
    }

    @EventListener
    void on(DishWithdrawalRequested event) {
        if (programmes.isPromised(event.productId(), clock.instant())) {
            throw new ConflictException(
                "this dish is the gift of your loyalty card, choose another gift in the Naddina restaurant app first",
                "DISH_IS_A_GIFT", Map.of());
        }
    }
}
