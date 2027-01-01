package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.LineView;
import com.amansi.cartordering.application.CartView;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record CartResponse(
    @Nullable CartLocationResponse location,
    List<CartLineResponse> lines,
    CartPriceResponse subtotal,
    CartPriceResponse savings,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public static CartResponse from(CartView view) {
        return new CartResponse(
            view.location() == null
                ? null
                : new CartLocationResponse(view.location().id(), view.location().name(), view.location().businessDisplayName()),
            view.lines().stream().map(CartResponse::lineOf).toList(),
            CartPriceResponse.from(view.subtotal()),
            CartPriceResponse.from(view.savings()),
            view.canOrder(),
            view.cannotOrderReason());
    }

    private static CartLineResponse lineOf(LineView line) {
        return new CartLineResponse(
            line.id(), line.productId(), line.productName(), line.imageUrl(),
            line.options().stream().map(option -> new CartOptionResponse(option.id(), option.name())).toList(),
            line.quantity(), CartPriceResponse.from(line.unitPrice()), CartPriceResponse.from(line.currentUnitPrice()), line.priceChanged(),
            CartPriceResponse.from(line.lineTotal()), line.available());
    }
}
