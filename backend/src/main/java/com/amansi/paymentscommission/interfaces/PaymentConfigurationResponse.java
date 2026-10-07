package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.PaymentConfigurationStatus;

public record PaymentConfigurationResponse(
    String provider, String mode, boolean secretKeyConfigured, boolean publishableKeyConfigured, boolean webhookSecretConfigured,
    String webhookPath, String currency) {

    static PaymentConfigurationResponse from(PaymentConfigurationStatus status) {
        return new PaymentConfigurationResponse(
            status.provider(), status.mode(), status.secretKeyConfigured(), status.publishableKeyConfigured(),
            status.webhookSecretConfigured(), status.webhookPath(), status.currency());
    }
}
