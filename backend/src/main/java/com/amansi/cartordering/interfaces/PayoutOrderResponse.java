package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.PayoutOrder;

import java.time.Instant;
import java.util.UUID;

public record PayoutOrderResponse(
    UUID id, String reference, String locationName, String status, long foodSales, boolean refunded, Instant paidAt) {

    static PayoutOrderResponse of(PayoutOrder order) {
        return new PayoutOrderResponse(
            order.id(), order.reference(), order.locationName(), order.status().name(), order.foodSales(),
            order.refunded(), order.paidAt());
    }
}
