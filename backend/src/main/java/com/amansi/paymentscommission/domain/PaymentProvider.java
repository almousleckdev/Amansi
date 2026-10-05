package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public interface PaymentProvider {

    ProviderPayment createPayment(Money amount, UUID orderId, String idempotencyKey);

    String clientSecretOf(String providerReference);

    ProviderPaymentState retrieve(String providerReference);

    CancelResult cancelPayment(String providerReference);

    ProviderRefund refund(String providerReference, Money amount, String idempotencyKey);

    PaymentEvent parseWebhook(byte[] rawBody, String signatureHeader);
}
