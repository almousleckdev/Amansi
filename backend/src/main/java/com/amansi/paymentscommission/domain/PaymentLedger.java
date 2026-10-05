package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.sharedkernel.ReportPeriod;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public interface PaymentLedger {

    record Entry(
        UUID paymentId, UUID orderId, PaymentStatus status, long amount, String currency, String provider,
        String providerReference, Instant createdAt, Instant capturedAt, Instant refundedAt) {
    }

    record Totals(
        long collectedCount, long collectedAmount, long refundedCount, long refundedAmount, long refundsPending,
        long refundsFailed) {
    }

    Page<Entry> page(Set<PaymentStatus> statuses, ReportPeriod period, PageRequest pageRequest);

    Totals totals(ReportPeriod period);
}
