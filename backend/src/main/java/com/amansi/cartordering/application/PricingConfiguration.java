package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.DeliveryFeeRamp;
import com.amansi.cartordering.domain.DeliveryFeeSchedule;
import com.amansi.cartordering.domain.DeliveryFeeTier;
import com.amansi.cartordering.domain.PricingConfig;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.security.SecureRandom;
import java.util.List;
import java.util.random.RandomGenerator;

@Configuration
class PricingConfiguration {

    @Bean
    PricingConfig pricingConfig(
            @Value("${amansi.pricing.delivery-tiers:3000:500,6000:1000}") List<String> deliveryTiers,
            @Value("${amansi.pricing.delivery-ramp-from-meters:6000}") long rampFromMeters,
            @Value("${amansi.pricing.delivery-max-meters-exclusive:16000}") long maxMetersExclusive,
            @Value("${amansi.pricing.delivery-ramp-fee-at-start:1500}") long rampFeeAtStart,
            @Value("${amansi.pricing.delivery-ramp-fee-at-end:2000}") long rampFeeAtEnd,
            @Value("${amansi.pricing.delivery-fee-rounding-step:50}") long roundingStep,
            @Value("${amansi.pricing.commission-basis-points:1500}") int commissionBasisPoints,
            @Value("${amansi.pricing.driver-fee:0}") long driverFee,
            @Value("${amansi.pricing.minimum-order:5000}") long minimumOrder) {
        var schedule = new DeliveryFeeSchedule(
            deliveryTiers.stream().map(PricingConfiguration::tierOf).toList(),
            new DeliveryFeeRamp(rampFromMeters, maxMetersExclusive, rampFeeAtStart, rampFeeAtEnd, roundingStep));
        return new PricingConfig(schedule, commissionBasisPoints, driverFee, minimumOrder);
    }

    private static DeliveryFeeTier tierOf(String text) {
        var parts = text.trim().split(":");
        if (parts.length != 2) {
            throw new IllegalStateException("a delivery tier must be written as <untilMeters>:<fee>, got " + text);
        }
        return new DeliveryFeeTier(Long.parseLong(parts[0].trim()), Long.parseLong(parts[1].trim()));
    }

    @Bean
    RandomGenerator orderReferenceRandom() {
        return new SecureRandom();
    }
}
