package com.amansi.cartordering.application;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record CheckoutQuote(
    Money subtotal,
    Money deliveryFee,
    Money commission,
    Money discount,
    List<CheckoutDiscount> discounts,
    List<CheckoutRejectedCode> rejectedCodes,
    Money total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason,
    Money minimumOrder,
    @Nullable CheckoutGift gift) {

    public CheckoutQuote {
        discounts = List.copyOf(discounts);
        rejectedCodes = List.copyOf(rejectedCodes);
    }

    public static CheckoutQuote unavailable(String reason, Money minimumOrder) {
        var zero = Money.zero(CurrencyCode.XOF);
        return new CheckoutQuote(zero, zero, zero, zero, List.of(), List.of(), zero, 0, false, reason, minimumOrder, null);
    }
}
