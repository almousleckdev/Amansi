package com.amansi.paymentscommission.application;

public record PaymentConfigurationStatus(
    String provider, String mode, boolean secretKeyConfigured, boolean publishableKeyConfigured, boolean webhookSecretConfigured,
    String webhookPath, String currency) {
}
