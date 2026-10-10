package com.amansi.referrals.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.referrals.domain.ReferralCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class ReferralCustomerDeletionListener {

    private final ReferralCustomerDataEraser eraser;

    ReferralCustomerDeletionListener(ReferralCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
