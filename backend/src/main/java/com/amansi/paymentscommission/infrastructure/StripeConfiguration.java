package com.amansi.paymentscommission.infrastructure;

import com.amansi.paymentscommission.domain.PaymentProvider;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.autoconfigure.condition.ConditionalOnProperty;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class StripeConfiguration {

    @Bean
    @ConditionalOnProperty(name = "amansi.payments.provider", havingValue = "stripe", matchIfMissing = true)
    PaymentProvider stripePaymentProvider(
            @Value("${amansi.payments.stripe.secret-key:}") String secretKey,
            @Value("${amansi.payments.stripe.webhook-secret:}") String webhookSecret,
            @Value("${amansi.payments.stripe.publishable-key:}") String publishableKey,
            @Value("${amansi.payments.stripe.api-base:}") String apiBase) {
        StripeKeyModes.requireSameMode(secretKey, publishableKey);
        return new StripePaymentProvider(secretKey, webhookSecret, apiBase.isBlank() ? null : apiBase);
    }
}
