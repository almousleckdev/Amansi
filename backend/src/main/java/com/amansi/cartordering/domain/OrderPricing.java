package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public final class OrderPricing {

    private static final long METRES_PER_KILOMETRE = 1000L;
    private static final long BASIS_POINTS_DENOMINATOR = 10_000L;

    private OrderPricing() {
    }

    public static OrderQuote quote(Money subtotal, double distanceMeters, PricingConfig config) {
        if (Double.isNaN(distanceMeters) || Double.isInfinite(distanceMeters) || distanceMeters < 0) {
            throw new IllegalArgumentException("the distance must be a non-negative finite number");
        }
        var metres = Math.round(distanceMeters);
        var currency = subtotal.currency();
        var distanceFee = Math.addExact(
            Math.multiplyExact(config.deliveryFeePerKm(), metres), METRES_PER_KILOMETRE / 2) / METRES_PER_KILOMETRE;
        var deliveryFee = Money.of(
            Math.min(config.deliveryMaxFee(), Math.addExact(config.deliveryBaseFee(), distanceFee)), currency);
        var commission = Money.of(
            Math.addExact(
                Math.multiplyExact(subtotal.amountMinorUnits(), (long) config.commissionRateBasisPoints()),
                BASIS_POINTS_DENOMINATOR / 2) / BASIS_POINTS_DENOMINATOR,
            currency);
        return new OrderQuote(
            subtotal, deliveryFee, commission, subtotal.add(deliveryFee).add(commission),
            config.commissionRateBasisPoints(), metres);
    }
}
