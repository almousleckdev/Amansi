package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PlacedTableOrder;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record TableOrderPlaced(
    UUID businessId, UUID customerId, UUID orderId, UUID visitId, String reference, int tableNumber) {

    static TableOrderPlaced of(PlacedTableOrder order) {
        return new TableOrderPlaced(
            order.businessId(), order.customerId(), order.orderId(), order.visitId(), order.reference(), order.tableNumber());
    }
}
