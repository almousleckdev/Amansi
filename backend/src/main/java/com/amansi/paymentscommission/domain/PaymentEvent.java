package com.amansi.paymentscommission.domain;

public record PaymentEvent(
        String providerEventId, PaymentEventType type, String paymentReference, long amountMinorUnits,
        String currency) {
}
