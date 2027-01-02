package com.amansi.loyalty.application;

import com.amansi.loyalty.domain.LoyaltySystemRepository;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class OrderGiftFreedListener {

    private final LoyaltySystemRepository gifts;

    OrderGiftFreedListener(LoyaltySystemRepository gifts) {
        this.gifts = gifts;
    }

    @ApplicationModuleListener
    void on(OrderGiftFreed event) {
        gifts.giveBack(event.orderId());
    }
}
