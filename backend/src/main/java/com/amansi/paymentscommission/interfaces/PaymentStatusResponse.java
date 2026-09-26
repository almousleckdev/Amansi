package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.Payment;

import java.util.UUID;

public record PaymentStatusResponse(UUID paymentId, String status, MoneyResponse amount) {

    static PaymentStatusResponse from(Payment payment) {
        return new PaymentStatusResponse(payment.id(), payment.status().name(), MoneyResponse.from(payment.amount()));
    }
}
