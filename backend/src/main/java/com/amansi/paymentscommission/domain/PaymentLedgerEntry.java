package com.amansi.paymentscommission.domain;

import java.time.Instant;
import java.util.UUID;

public record PaymentLedgerEntry(
    UUID paymentId, UUID orderId, PaymentStatus status, long amount, String currency, String provider,
    String providerReference, Instant createdAt, Instant capturedAt, Instant refundedAt) {
}
