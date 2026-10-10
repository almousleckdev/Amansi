package com.amansi.cartordering.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.cartordering.domain.OrderCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class OrderCustomerDeletionListener {

    private final OrderCustomerDataEraser eraser;

    OrderCustomerDeletionListener(OrderCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
