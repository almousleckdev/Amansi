package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.Money;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.SubscriptionStatus;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionView(
    UUID businessId,
    String businessName,
    BusinessStatus businessStatus,
    Money monthlyFee,
    Instant dueAt,
    Instant graceEndsAt,
    SubscriptionStatus status,
    boolean suspendedForNonPayment,
    @Nullable Instant lastPaymentAt) {
}
