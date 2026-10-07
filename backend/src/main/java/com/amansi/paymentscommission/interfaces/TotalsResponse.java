package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.PaymentLedgerTotals;

public record TotalsResponse(
    long collectedCount, long collectedAmount, long refundedCount, long refundedAmount, long refundsPending,
    long refundsFailed) {

    static TotalsResponse of(PaymentLedgerTotals totals) {
        return new TotalsResponse(
            totals.collectedCount(), totals.collectedAmount(), totals.refundedCount(), totals.refundedAmount(),
            totals.refundsPending(), totals.refundsFailed());
    }
}
