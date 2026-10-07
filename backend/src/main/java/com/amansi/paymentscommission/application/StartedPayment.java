package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.PaymentStatus;
import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record StartedPayment(UUID paymentId, PaymentStatus status, Money amount, String clientSecret) {
}
