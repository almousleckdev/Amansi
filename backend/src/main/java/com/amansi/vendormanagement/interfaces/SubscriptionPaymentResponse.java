package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.SubscriptionPayment;

import java.time.Instant;
import java.util.UUID;

public record SubscriptionPaymentResponse(
    UUID id, int months, long amount, String currency, Instant periodStart, Instant periodEnd, Instant paidAt,
    String reference) {

    static SubscriptionPaymentResponse from(SubscriptionPayment payment) {
        return new SubscriptionPaymentResponse(
            payment.id(), payment.months(), payment.amountMinorUnits(), payment.currency(), payment.periodStart(),
            payment.periodEnd(), payment.paidAt(), payment.reference());
    }
}
