package com.amansi.notifications.application;

import com.amansi.notifications.domain.NotificationAccountDataEraser;
import com.amansi.vendormanagement.application.VendorBusinessClosed;
import com.amansi.vendormanagement.application.VendorStaffAccountDeleted;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class NotificationVendorStaffDeletionListener {

    private final NotificationAccountDataEraser eraser;

    NotificationVendorStaffDeletionListener(NotificationAccountDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(VendorStaffAccountDeleted event) {
        eraser.eraseFor(event.staffAccountId());
    }

    @ApplicationModuleListener
    void on(VendorBusinessClosed event) {
        event.staffAccountIds().forEach(eraser::eraseFor);
    }
}
