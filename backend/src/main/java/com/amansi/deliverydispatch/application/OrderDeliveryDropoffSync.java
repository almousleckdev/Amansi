package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.DeliveryDropoffSync;
import com.amansi.cartordering.application.DropoffDetailsChange;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
class OrderDeliveryDropoffSync implements DeliveryDropoffSync {

    private final DispatchService dispatch;

    OrderDeliveryDropoffSync(DispatchService dispatch) {
        this.dispatch = dispatch;
    }

    @Override
    public void sync(UUID orderId, DropoffDetailsChange details) {
        dispatch.changeDropoffDetailsOf(orderId, details);
    }
}
