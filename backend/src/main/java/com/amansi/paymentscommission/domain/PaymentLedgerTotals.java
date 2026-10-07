package com.amansi.paymentscommission.domain;

public record PaymentLedgerTotals(
    long collectedCount, long collectedAmount, long refundedCount, long refundedAmount, long refundsPending,
    long refundsFailed) {
}
