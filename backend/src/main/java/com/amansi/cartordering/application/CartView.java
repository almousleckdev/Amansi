package com.amansi.cartordering.application;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record CartView(
    @Nullable LocationSummary location,
    List<LineView> lines,
    Money subtotal,
    boolean canOrder,
    @Nullable String cannotOrderReason) {

    public record LocationSummary(UUID id, String name, String businessDisplayName) {
    }

    public record OptionView(UUID id, @Nullable String name, @Nullable Money priceDelta) {
    }

    public record LineView(
        UUID id,
        UUID productId,
        @Nullable String productName,
        @Nullable String imageUrl,
        List<OptionView> options,
        int quantity,
        Money unitPrice,
        @Nullable Money currentUnitPrice,
        boolean priceChanged,
        @Nullable Money lineTotal,
        boolean available) {
    }

    public static CartView empty() {
        return new CartView(null, List.of(), Money.zero(CurrencyCode.XOF), false, "EMPTY_CART");
    }
}
