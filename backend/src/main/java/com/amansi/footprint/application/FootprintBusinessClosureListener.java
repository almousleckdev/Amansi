package com.amansi.footprint.application;

import com.amansi.footprint.domain.FootprintBusinessDataEraser;
import com.amansi.vendormanagement.application.VendorBusinessClosed;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class FootprintBusinessClosureListener {

    private final FootprintBusinessDataEraser eraser;

    FootprintBusinessClosureListener(FootprintBusinessDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        eraser.eraseFor(event.businessId());
    }
}
