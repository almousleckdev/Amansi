package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.Payment;

import java.time.Instant;
import java.util.UUID;

public record AdminPaymentResponse(
    UUID id, UUID orderId, UUID businessId, String status, MoneyResponse amount, String providerReference,
    Instant updatedAt) {

    static AdminPaymentResponse from(Payment payment) {
        return new AdminPaymentResponse(
            payment.id(), payment.orderId(), payment.businessId(), payment.status().name(),
            MoneyResponse.from(payment.amount()), payment.providerReference(), payment.updatedAt());
    }
}
