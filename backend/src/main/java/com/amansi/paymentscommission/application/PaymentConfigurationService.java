package com.amansi.paymentscommission.application;

import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
public class PaymentConfigurationService {

    private static final String WEBHOOK_PATH = "/api/v1/payments/webhooks/stripe";

    private final String provider;
    private final String secretKey;
    private final String publishableKey;
    private final String webhookSecret;

    public PaymentConfigurationService(
            @Value("${amansi.payments.provider:stripe}") String provider,
            @Value("${amansi.payments.stripe.secret-key:}") String secretKey,
            @Value("${amansi.payments.stripe.publishable-key:}") String publishableKey,
            @Value("${amansi.payments.stripe.webhook-secret:}") String webhookSecret) {
        this.provider = provider;
        this.secretKey = secretKey;
        this.publishableKey = publishableKey;
        this.webhookSecret = webhookSecret;
    }

    @RequiresPermission(Permission.FINANCE_READ)
    public PaymentConfigurationStatus status() {
        return new PaymentConfigurationStatus(
            provider.toUpperCase(), modeOf(secretKey), !secretKey.isBlank(), !publishableKey.isBlank(),
            !webhookSecret.isBlank(), WEBHOOK_PATH, "XOF");
    }

    private static String modeOf(String key) {
        if (key.isBlank()) {
            return "NOT_CONFIGURED";
        }
        return key.startsWith("sk_live_") || key.startsWith("rk_live_") ? "LIVE" : "TEST";
    }
}
