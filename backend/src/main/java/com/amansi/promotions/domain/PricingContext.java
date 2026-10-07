package com.amansi.promotions.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record PricingContext(
    UUID customerId,
    boolean newCustomer,
    UUID businessId,
    UUID locationId,
    long foodSubtotal,
    long deliveryFee,
    long commission,
    List<String> couponCodes,
    Instant now) {

    public PricingContext {
        if (foodSubtotal < 0 || deliveryFee < 0 || commission < 0) {
            throw new IllegalArgumentException("amounts cannot be negative");
        }
        couponCodes = List.copyOf(couponCodes);
    }

    public long undiscountedTotal() {
        return foodSubtotal + deliveryFee + commission;
    }

    public long baseOf(DiscountTarget target) {
        return switch (target) {
            case FOOD -> foodSubtotal;
            case DELIVERY_FEE -> deliveryFee;
            case SERVICE_FEE -> commission;
        };
    }
}
