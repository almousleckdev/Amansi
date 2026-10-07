package com.amansi.cartordering.interfaces;

import static com.amansi.cartordering.interfaces.ReportCurrency.CURRENCY;

import com.amansi.cartordering.domain.BalancePage;
import java.util.List;

public record BalancesResponse(
    String currency, List<BalanceReportResponse> items, int page, int size, long total, long awaitingPayoutTotal) {

    public static BalancesResponse of(BalancePage page) {
        return new BalancesResponse(
            CURRENCY, page.items().stream().map(BalanceReportResponse::of).toList(), page.page(), page.size(), page.total(),
            page.awaitingPayoutTotal());
    }
}
