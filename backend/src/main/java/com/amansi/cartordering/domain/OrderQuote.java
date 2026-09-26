package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

public record OrderQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money total,
    int commissionRateBasisPoints,
    long distanceMeters) {
}
