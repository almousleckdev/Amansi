package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.UUID;

public record PaidFood(UUID businessId, UUID customerId, UUID locationId, String businessName, long amountMinorUnits, Instant finishedAt) {
}
