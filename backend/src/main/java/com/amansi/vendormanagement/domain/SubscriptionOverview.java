package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionOverview(
    UUID businessId,
    String businessName,
    BusinessStatus businessStatus,
    long monthlyFeeMinorUnits,
    Instant dueAt,
    boolean suspendedForNonPayment,
    @Nullable Instant lastPaymentAt) {
}
