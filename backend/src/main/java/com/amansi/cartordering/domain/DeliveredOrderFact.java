package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record DeliveredOrderFact(UUID orderId, long foodSubtotalMinorUnits, Instant deliveredAt) {
}
