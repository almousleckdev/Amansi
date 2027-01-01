package com.amansi.cartordering.domain;

import java.util.UUID;

public record PlacedTableOrder(
    UUID orderId, UUID visitId, UUID customerId, UUID businessId, String businessName, String reference, int tableNumber) {
}
