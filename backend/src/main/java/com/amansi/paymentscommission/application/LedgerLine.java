package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderFinanceSummary;
import com.amansi.paymentscommission.domain.PaymentLedgerEntry;
import org.jspecify.annotations.Nullable;

public record LedgerLine(PaymentLedgerEntry entry, @Nullable OrderFinanceSummary order) {
}
