package com.amansi.paymentscommission.application;

import com.amansi.cartordering.application.OrderFinanceSummary;
import com.amansi.paymentscommission.domain.PaymentLedger.Entry;
import org.jspecify.annotations.Nullable;

public record LedgerLine(Entry entry, @Nullable OrderFinanceSummary order) {
}
