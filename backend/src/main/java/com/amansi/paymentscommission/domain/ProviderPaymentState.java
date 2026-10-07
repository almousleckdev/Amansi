package com.amansi.paymentscommission.domain;

public record ProviderPaymentState(ProviderPaymentStateStatus status, long amountMinorUnits, String currency) {
}
