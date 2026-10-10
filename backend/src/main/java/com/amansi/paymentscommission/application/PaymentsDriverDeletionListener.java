package com.amansi.paymentscommission.application;

import com.amansi.driveridentity.application.DriverAccountDeleted;
import com.amansi.paymentscommission.domain.DriverPayoutDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class PaymentsDriverDeletionListener {

    private final DriverPayoutDataEraser eraser;

    PaymentsDriverDeletionListener(DriverPayoutDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(event.driverId());
    }
}
