package com.amansi.paymentscommission.application;

import com.amansi.sharedkernel.Money;

public record DriverEarningsSummary(int deliveries, Money earning, Money available, Money pending, Money paidOut) {
}
