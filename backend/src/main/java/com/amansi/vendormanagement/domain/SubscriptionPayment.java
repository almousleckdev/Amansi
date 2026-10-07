package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionPayment(
    UUID id,
    UUID businessId,
    int months,
    long amountMinorUnits,
    String currency,
    Instant periodStart,
    Instant periodEnd,
    Instant paidAt,
    String reference,
    @Nullable UUID recordedBy) {
}
