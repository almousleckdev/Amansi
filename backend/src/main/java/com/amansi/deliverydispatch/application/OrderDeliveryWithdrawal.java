package com.amansi.deliverydispatch.application;

import com.amansi.cartordering.application.DeliveryWithdrawal;
import org.springframework.stereotype.Component;

import java.util.UUID;

@Component
class OrderDeliveryWithdrawal implements DeliveryWithdrawal {

    private final DispatchService dispatch;

    OrderDeliveryWithdrawal(DispatchService dispatch) {
        this.dispatch = dispatch;
    }

    @Override
    public void withdraw(UUID orderId) {
        dispatch.withdrawDeliveryOf(orderId);
    }
}
