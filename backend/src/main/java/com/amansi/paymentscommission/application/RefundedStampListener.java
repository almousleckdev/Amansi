package com.amansi.paymentscommission.application;

import com.amansi.loyalty.application.LoyaltyVisitService;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class RefundedStampListener {

    private final LoyaltyVisitService loyalty;

    RefundedStampListener(LoyaltyVisitService loyalty) {
        this.loyalty = loyalty;
    }

    @ApplicationModuleListener
    void on(PaymentRefunded event) {
        loyalty.takeBack(event.orderId());
    }
}
