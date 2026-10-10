package com.amansi.notifications.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.notifications.domain.NotificationAccountDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class NotificationCustomerDeletionListener {

    private final NotificationAccountDataEraser eraser;

    NotificationCustomerDeletionListener(NotificationAccountDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
