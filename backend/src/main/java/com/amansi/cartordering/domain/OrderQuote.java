package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public record OrderQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money driverFee,
    Money total,
    long distanceMeters) {
}
