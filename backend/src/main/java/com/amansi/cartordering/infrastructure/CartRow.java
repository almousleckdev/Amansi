package com.amansi.cartordering.infrastructure;

import com.amansi.cartordering.domain.CartStatus;
import java.time.Instant;
import java.util.UUID;

record CartRow(
    UUID id, UUID customerId, UUID businessId, UUID locationId, CartStatus status, Instant createdAt,
    Instant updatedAt) {
}
