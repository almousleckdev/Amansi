package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.Optional;

public final class OrderPricing {

    private OrderPricing() {
    }

    public static Optional<OrderQuote> quote(Money subtotal, double distanceMeters, PricingConfig config) {
        var metres = metresOf(distanceMeters);
        var fee = config.deliveryFees().feeFor(metres);
        if (fee.isEmpty()) {
            return Optional.empty();
        }
        return Optional.of(build(subtotal, Money.of(fee.getAsLong(), subtotal.currency()), metres, config));
    }

    public static OrderQuote undeliverable(Money subtotal, double distanceMeters, PricingConfig config) {
        return build(subtotal, Money.zero(subtotal.currency()), metresOf(distanceMeters), config);
    }

    public static boolean meetsMinimum(Money subtotal, PricingConfig config) {
        return subtotal.amountMinorUnits() >= config.minimumOrder();
    }

    private static long metresOf(double distanceMeters) {
        if (Double.isNaN(distanceMeters) || Double.isInfinite(distanceMeters) || distanceMeters < 0) {
            throw new IllegalArgumentException("the distance must be a non-negative finite number");
        }
        return Math.round(distanceMeters);
    }

    private static OrderQuote build(Money subtotal, Money deliveryFee, long metres, PricingConfig config) {
        var currency = subtotal.currency();
        var commission = Money.of(config.commissionOn(subtotal.amountMinorUnits()), currency);
        return new OrderQuote(
            subtotal, deliveryFee, commission, Money.of(config.driverFee(), currency),
            subtotal.add(deliveryFee).add(commission), metres);
    }
}
