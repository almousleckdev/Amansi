package com.amansi.cartordering.application;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record CartView(
    @Nullable LocationSummary location,
    List<LineView> lines,
    Money subtotal,
    Money savings,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public static CartView empty() {
        return new CartView(null, List.of(), Money.zero(CurrencyCode.XOF), Money.zero(CurrencyCode.XOF), false, "EMPTY_CART");
    }
}
