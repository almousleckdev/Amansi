package com.amansi.paymentscommission.domain;

public record ProviderPaymentState(Status status, long amountMinorUnits, String currency) {

    public enum Status { SUCCEEDED, CANCELLED, PENDING }
}
