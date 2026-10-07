package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.StartedPayment;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record StartPaymentResponse(
    UUID paymentId, String status, MoneyResponse amount, String clientSecret, @Nullable String publishableKey) {

    static StartPaymentResponse from(StartedPayment started, @Nullable String publishableKey) {
        return new StartPaymentResponse(
            started.paymentId(), started.status().name(), MoneyResponse.from(started.amount()), started.clientSecret(),
            publishableKey);
    }
}
