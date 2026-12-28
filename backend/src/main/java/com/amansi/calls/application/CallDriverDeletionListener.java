package com.amansi.calls.application;

import com.amansi.calls.domain.CallDataEraser;
import com.amansi.calls.domain.CallParty;
import com.amansi.calls.domain.CallRole;
import com.amansi.driveridentity.application.DriverAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class CallDriverDeletionListener {

    private final CallDataEraser eraser;

    CallDriverDeletionListener(CallDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(new CallParty(CallRole.RIDER, event.driverId()));
    }
}
