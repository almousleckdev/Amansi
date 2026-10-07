package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.application.SubscriptionView;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionResponse(
    UUID businessId,
    String businessName,
    String businessStatus,
    long monthlyFee,
    String currency,
    Instant dueAt,
    Instant graceEndsAt,
    String status,
    boolean suspendedForNonPayment,
    @Nullable Instant lastPaymentAt) {

    static SubscriptionResponse from(SubscriptionView view) {
        return new SubscriptionResponse(
            view.businessId(), view.businessName(), view.businessStatus().name(), view.monthlyFee().amountMinorUnits(),
            view.monthlyFee().currency().name(), view.dueAt(), view.graceEndsAt(), view.status().name(),
            view.suspendedForNonPayment(), view.lastPaymentAt());
    }
}
