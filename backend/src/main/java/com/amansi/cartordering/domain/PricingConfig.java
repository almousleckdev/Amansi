package com.amansi.cartordering.domain;

public record PricingConfig(
    DeliveryFeeSchedule deliveryFees, int commissionBasisPoints, long driverFee, long minimumOrder) {

    private static final int BASIS_POINTS = 10_000;

    public PricingConfig {
        if (commissionBasisPoints < 0 || commissionBasisPoints > BASIS_POINTS || driverFee < 0 || minimumOrder < 0
                || driverFee > deliveryFees.maxFee()) {
            throw new IllegalArgumentException("invalid pricing configuration");
        }
    }

    public long commissionOn(long foodSubtotal) {
        return Math.floorDiv(Math.multiplyExact(foodSubtotal, (long) commissionBasisPoints) + BASIS_POINTS / 2, BASIS_POINTS);
    }
}
