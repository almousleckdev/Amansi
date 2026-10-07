package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.OrderReadyForPickup;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class OrderReadyForPickupListener {

    private final DispatchService dispatch;

    OrderReadyForPickupListener(DispatchService dispatch) {
        this.dispatch = dispatch;
    }

    @ApplicationModuleListener
    void on(OrderReadyForPickup event) {
        dispatch.createTaskFor(event);
    }
}
