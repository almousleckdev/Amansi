package com.amansi.deliverydispatch.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.deliverydispatch.domain.DeliveryCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class DeliveryCustomerDeletionListener {

    private final DeliveryCustomerDataEraser eraser;

    DeliveryCustomerDeletionListener(DeliveryCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
