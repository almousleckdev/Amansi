package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record OrderDiscount(
    OrderDiscountSource source,
    UUID sourceId,
    String label,
    OrderDiscountTarget target,
    Money amount,
    Money platformFunded,
    Money vendorFunded) {

    public OrderDiscount {
        if (amount.amountMinorUnits() <= 0 || !platformFunded.add(vendorFunded).equals(amount)) {
            throw new IllegalArgumentException("a discount is positive and its funding adds up to it");
        }
    }
}
