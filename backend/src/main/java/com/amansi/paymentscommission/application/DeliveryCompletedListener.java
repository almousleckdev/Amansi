package com.amansi.paymentscommission.application;

import com.amansi.deliverydispatch.application.DeliveryCompleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DeliveryCompletedListener {

    private final DriverEarningsService earnings;

    DeliveryCompletedListener(DriverEarningsService earnings) {
        this.earnings = earnings;
    }

    @ApplicationModuleListener
    void on(DeliveryCompleted event) {
        earnings.record(event);
    }
}
