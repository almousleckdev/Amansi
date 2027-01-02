package com.amansi.promotions.domain;

import java.time.Instant;
import java.time.ZoneId;
import java.util.ArrayList;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public record PricingContext(
    UUID customerId,
    boolean newCustomer,
    UUID businessId,
    UUID locationId,
    List<OrderedDish> dishes,
    long deliveryFee,
    long commission,
    List<String> couponCodes,
    Instant now,
    ZoneId zone) {

    public PricingContext {
        if (deliveryFee < 0 || commission < 0) {
            throw new IllegalArgumentException("amounts cannot be negative");
        }
        dishes = List.copyOf(dishes);
        couponCodes = List.copyOf(couponCodes);
    }

    Optional<OrderedDish> dishOf(UUID productId) {
        return dishes.stream().filter(dish -> dish.productId().equals(productId)).findFirst();
    }

    PricingContext withOneLessOf(OrderedDish served) {
        var index = dishes.indexOf(served);
        var left = new ArrayList<>(dishes);
        left.set(index, served.withOneLess());
        return new PricingContext(
            customerId, newCustomer, businessId, locationId, left, deliveryFee, commission, couponCodes, now, zone);
    }

    public long foodSubtotal() {
        return dishes.stream().mapToLong(OrderedDish::total).sum();
    }

    public long undiscountedTotal() {
        return foodSubtotal() + deliveryFee + commission;
    }

    public long baseOf(DiscountTarget target) {
        return switch (target) {
            case FOOD -> foodSubtotal();
            case DELIVERY_FEE -> deliveryFee;
            case SERVICE_FEE -> commission;
        };
    }
}
