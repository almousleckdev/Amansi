package com.amansi.paymentscommission.interfaces;

import static com.amansi.paymentscommission.interfaces.LedgerCurrency.CURRENCY;

import com.amansi.paymentscommission.application.LedgerLine;
import com.amansi.paymentscommission.domain.PaymentLedgerTotals;
import com.amansi.sharedkernel.Page;
import java.util.List;

public record VendorLedgerResponse(
    String currency, TotalsResponse totals, List<VendorTransaction> items, int page, int size, long total) {

    public static VendorLedgerResponse of(Page<LedgerLine> page, PaymentLedgerTotals totals) {
        return new VendorLedgerResponse(
            CURRENCY, TotalsResponse.of(totals), page.items().stream().map(VendorTransaction::of).toList(),
            page.page(), page.size(), page.total());
    }
}
