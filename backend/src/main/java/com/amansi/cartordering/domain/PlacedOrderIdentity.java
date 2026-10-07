package com.amansi.cartordering.domain;

import java.util.UUID;

public record PlacedOrderIdentity(UUID businessId, UUID customerId, String businessName, String reference) {
}
