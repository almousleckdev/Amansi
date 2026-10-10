package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.DriverEarningsSummary;
import com.amansi.sharedkernel.Money;

public record DriverEarningsSummaryResponse(
    int deliveries,
    MoneyResponse earning,
    MoneyResponse tips,
    MoneyResponse available,
    MoneyResponse pending,
    MoneyResponse paidOut,
    MoneyResponse minimumWithdrawal) {

    static DriverEarningsSummaryResponse from(DriverEarningsSummary summary, Money minimumWithdrawal) {
        return new DriverEarningsSummaryResponse(
            summary.deliveries(), MoneyResponse.from(summary.earning()), MoneyResponse.from(summary.tips()),
            MoneyResponse.from(summary.available()),
            MoneyResponse.from(summary.pending()), MoneyResponse.from(summary.paidOut()),
            MoneyResponse.from(minimumWithdrawal));
    }
}
