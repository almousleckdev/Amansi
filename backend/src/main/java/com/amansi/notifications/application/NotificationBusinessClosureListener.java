package com.amansi.notifications.application;

import com.amansi.vendormanagement.application.VendorBusinessClosed;
import com.amansi.notifications.domain.NotificationBusinessDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class NotificationBusinessClosureListener {

    private final NotificationBusinessDataEraser eraser;

    NotificationBusinessClosureListener(NotificationBusinessDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        eraser.eraseFor(event.businessId());
    }
}
