package com.amansi.notifications.application;

import com.amansi.driveridentity.application.DriverAccountDeleted;
import com.amansi.notifications.domain.NotificationAccountDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class NotificationDriverDeletionListener {

    private final NotificationAccountDataEraser eraser;

    NotificationDriverDeletionListener(NotificationAccountDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(DriverAccountDeleted event) {
        eraser.eraseFor(event.driverId());
    }
}
