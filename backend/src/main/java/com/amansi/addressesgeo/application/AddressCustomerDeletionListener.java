package com.amansi.addressesgeo.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.addressesgeo.domain.AddressCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class AddressCustomerDeletionListener {

    private final AddressCustomerDataEraser eraser;

    AddressCustomerDeletionListener(AddressCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
