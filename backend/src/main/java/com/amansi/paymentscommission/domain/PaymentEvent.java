package com.amansi.paymentscommission.domain;

import org.jspecify.annotations.Nullable;

public record PaymentEvent(
        String providerEventId, PaymentEventType type, String paymentReference, long amountMinorUnits,
        String currency, @Nullable String refundReference) {
}
