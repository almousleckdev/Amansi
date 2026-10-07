package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CheckoutQuote;
import com.amansi.cartordering.interfaces.CartPriceResponse;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record CheckoutQuoteResponse(
    CartPriceResponse subtotal,
    CartPriceResponse deliveryFee,
    CartPriceResponse commission,
    CartPriceResponse discount,
    List<OrderDiscountResponse> discounts,
    List<CheckoutRejectedCodeResponse> rejectedCodes,
    CartPriceResponse total,
    long distanceMeters,
    boolean canOrder,
    @Nullable String cannotOrderReason,
    CartPriceResponse minimumOrder) {

    static CheckoutQuoteResponse from(CheckoutQuote quote) {
        return new CheckoutQuoteResponse(
            CartPriceResponse.from(quote.subtotal()), CartPriceResponse.from(quote.deliveryFee()), CartPriceResponse.from(quote.commission()),
            CartPriceResponse.from(quote.discount()),
            quote.discounts().stream()
                .map(discount -> new OrderDiscountResponse(discount.source(), discount.label(), discount.target(), CartPriceResponse.from(discount.amount())))
                .toList(),
            quote.rejectedCodes().stream().map(rejected -> new CheckoutRejectedCodeResponse(rejected.code(), rejected.reason())).toList(),
            CartPriceResponse.from(quote.total()), quote.distanceMeters(), quote.canOrder(), quote.cannotOrderReason(),
            CartPriceResponse.from(quote.minimumOrder()));
    }
}
