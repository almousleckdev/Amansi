package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PlacedTableOrder;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableOrderUnanswered(
    UUID businessId, UUID customerId, UUID orderId, UUID visitId, String reference, String businessName, int tableNumber) {

    static TableOrderUnanswered of(PlacedTableOrder order) {
        return new TableOrderUnanswered(
            order.businessId(), order.customerId(), order.orderId(), order.visitId(), order.reference(), order.businessName(),
            order.tableNumber());
    }
}
