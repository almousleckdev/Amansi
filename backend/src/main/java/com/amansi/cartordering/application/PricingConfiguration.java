package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.PricingConfig;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.security.SecureRandom;
import java.util.random.RandomGenerator;

@Configuration
class PricingConfiguration {

    @Bean
    PricingConfig pricingConfig(
            @Value("${amansi.pricing.delivery-base-fee:500}") long deliveryBaseFee,
            @Value("${amansi.pricing.delivery-fee-per-km:100}") long deliveryFeePerKm,
            @Value("${amansi.pricing.delivery-max-fee:3000}") long deliveryMaxFee,
            @Value("${amansi.pricing.commission-rate-basis-points:1500}") int commissionRateBasisPoints) {
        return new PricingConfig(deliveryBaseFee, deliveryFeePerKm, deliveryMaxFee, commissionRateBasisPoints);
    }

    @Bean
    RandomGenerator orderReferenceRandom() {
        return new SecureRandom();
    }
}
