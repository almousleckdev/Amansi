package com.amansi.referrals.application;

import com.amansi.cartordering.application.OrderPaid;
import com.amansi.cartordering.application.OrderStatusChanged;
import com.amansi.cartordering.domain.OrderStatus;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ReferralOrderListener {

    private final ReferralQualificationService qualification;
    private final ReferralUnlockService unlock;

    ReferralOrderListener(ReferralQualificationService qualification, ReferralUnlockService unlock) {
        this.qualification = qualification;
        this.unlock = unlock;
    }

    @ApplicationModuleListener
    void on(OrderPaid event) {
        qualification.reevaluate(event.customerId());
    }

    @ApplicationModuleListener
    void on(OrderStatusChanged event) {
        if (!event.status().isFinal()) {
            return;
        }
        if (event.status() == OrderStatus.DELIVERED) {
            unlock.customerReceivedAnOrder(event.customerId());
        }
        qualification.reevaluate(event.customerId());
    }
}
