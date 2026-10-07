package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public record OrderQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money driverFee,
    Money discount,
    Money total,
    long distanceMeters) {

    public OrderQuote {
        var expected = subtotal.add(deliveryFee).add(commission).subtract(discount);
        if (!expected.equals(total)) {
            throw new IllegalArgumentException("the total is the subtotal, the delivery fee and the commission less the discount");
        }
    }

    public OrderQuote(Money subtotal, Money deliveryFee, Money commission, Money driverFee, Money total, long distanceMeters) {
        this(subtotal, deliveryFee, commission, driverFee, Money.zero(subtotal.currency()), total, distanceMeters);
    }

    public Money totalBeforeDiscount() {
        return subtotal.add(deliveryFee).add(commission);
    }

    public OrderQuote withDiscount(Money discount) {
        return new OrderQuote(subtotal, deliveryFee, commission, driverFee, discount, totalBeforeDiscount().subtract(discount), distanceMeters);
    }
}
