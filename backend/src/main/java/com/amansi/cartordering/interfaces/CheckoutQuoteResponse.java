package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CheckoutQuote;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import org.jspecify.annotations.Nullable;

public record CheckoutQuoteResponse(
    Price subtotal,
    Price deliveryFee,
    Price commission,
    Price total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    static CheckoutQuoteResponse from(CheckoutQuote quote) {
        return new CheckoutQuoteResponse(
            Price.from(quote.subtotal()), Price.from(quote.deliveryFee()), Price.from(quote.commission()),
            Price.from(quote.total()), quote.distanceMeters(), quote.canOrder(), quote.cannotOrderReason());
    }
}
