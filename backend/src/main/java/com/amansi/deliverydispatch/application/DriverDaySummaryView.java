package com.amansi.deliverydispatch.application;

import com.amansi.sharedkernel.Money;

public record DriverDaySummaryView(int deliveries, Money earning, long onlineSeconds) {
}
