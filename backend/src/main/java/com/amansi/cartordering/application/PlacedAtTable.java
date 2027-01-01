package com.amansi.cartordering.application;

import java.util.UUID;

public record PlacedAtTable(UUID visitId, UUID orderId) {
}
