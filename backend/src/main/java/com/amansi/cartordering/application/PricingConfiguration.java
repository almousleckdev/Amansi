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
            @Value("${amansi.pricing.service-fee:750}") long serviceFee,
            @Value("${amansi.pricing.driver-fee:150}") long driverFee) {
        return new PricingConfig(deliveryBaseFee, deliveryFeePerKm, deliveryMaxFee, serviceFee, driverFee);
    }

    @Bean
    RandomGenerator orderReferenceRandom() {
        return new SecureRandom();
    }
}
