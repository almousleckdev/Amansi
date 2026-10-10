package com.amansi.footprint.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.footprint.domain.FootprintCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class FootprintCustomerDeletionListener {

    private final FootprintCustomerDataEraser eraser;

    FootprintCustomerDeletionListener(FootprintCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
