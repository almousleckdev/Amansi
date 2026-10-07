package com.amansi.paymentscommission.interfaces;

import static com.amansi.paymentscommission.interfaces.LedgerCurrency.CURRENCY;

import com.amansi.paymentscommission.application.LedgerLine;
import com.amansi.paymentscommission.domain.PaymentLedgerTotals;
import com.amansi.sharedkernel.Page;
import java.util.List;

public record AdminLedgerResponse(
    String currency, TotalsResponse totals, List<AdminTransaction> items, int page, int size, long total) {

    public static AdminLedgerResponse of(Page<LedgerLine> page, PaymentLedgerTotals totals) {
        return new AdminLedgerResponse(
            CURRENCY, TotalsResponse.of(totals), page.items().stream().map(AdminTransaction::of).toList(),
            page.page(), page.size(), page.total());
    }
}
