package com.amansi.cartordering.domain;

public record PricingConfig(long deliveryBaseFee, long deliveryFeePerKm, long deliveryMaxFee, long serviceFee, long driverFee) {

    public PricingConfig {
        if (deliveryBaseFee < 0 || deliveryFeePerKm < 0 || deliveryMaxFee < deliveryBaseFee || serviceFee < 0
                || driverFee < 0) {
            throw new IllegalArgumentException("invalid pricing configuration");
        }
    }
}
