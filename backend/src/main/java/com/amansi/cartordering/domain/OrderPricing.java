package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public final class OrderPricing {

    private static final long METRES_PER_KILOMETRE = 1000L;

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
        var commission = Money.of(config.serviceFee(), currency);
        return new OrderQuote(
            subtotal, deliveryFee, commission, Money.of(config.driverFee(), currency),
            subtotal.add(deliveryFee).add(commission), metres);
    }
}
