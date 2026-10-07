package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.BusinessPayoutDetail;
import com.amansi.cartordering.interfaces.BalanceReportResponse;

import java.util.List;

public record BusinessPayoutResponse(String currency, BalanceReportResponse balance, List<LocationBalanceResponse> locations) {

    public static BusinessPayoutResponse of(BusinessPayoutDetail detail) {
        return new BusinessPayoutResponse(
            ReportCurrency.CURRENCY, BalanceReportResponse.of(detail.balance()),
            detail.locations().stream().map(LocationBalanceResponse::of).toList());
    }
}
