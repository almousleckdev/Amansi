package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.StartedPayment;

import java.util.UUID;

public record StartPaymentResponse(UUID paymentId, String status, MoneyResponse amount, String clientSecret) {

    static StartPaymentResponse from(StartedPayment started) {
        return new StartPaymentResponse(
            started.paymentId(), started.status().name(), MoneyResponse.from(started.amount()), started.clientSecret());
    }
}
