package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverPersonalDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DriverPersonalDataDeletionListener {

    private final DriverPersonalDataEraser eraser;

    DriverPersonalDataDeletionListener(DriverPersonalDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(event.driverId());
    }
}
