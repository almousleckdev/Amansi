package com.amansi.cartordering.application;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

public record CheckoutQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public static CheckoutQuote unavailable(String reason) {
        var zero = Money.zero(CurrencyCode.XOF);
        return new CheckoutQuote(zero, zero, zero, zero, 0, false, reason);
    }
}
