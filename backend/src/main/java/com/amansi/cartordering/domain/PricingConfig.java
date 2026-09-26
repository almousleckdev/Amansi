package com.amansi.cartordering.domain;

public record PricingConfig(long deliveryBaseFee, long deliveryFeePerKm, long deliveryMaxFee, int commissionRateBasisPoints) {

    public PricingConfig {
        if (deliveryBaseFee < 0 || deliveryFeePerKm < 0 || deliveryMaxFee < deliveryBaseFee
                || commissionRateBasisPoints < 0 || commissionRateBasisPoints > 10_000) {
            throw new IllegalArgumentException("invalid pricing configuration");
        }
    }
}
