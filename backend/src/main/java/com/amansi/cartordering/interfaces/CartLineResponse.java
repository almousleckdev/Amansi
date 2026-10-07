package com.amansi.cartordering.interfaces;

import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record CartLineResponse(
    UUID id,
    UUID productId,
    @Nullable String productName,
    @Nullable String imageUrl,
    List<CartOptionResponse> options,
    int quantity,
    CartPriceResponse unitPrice,
    @Nullable CartPriceResponse currentUnitPrice,
    boolean priceChanged,
    @Nullable CartPriceResponse lineTotal,
    boolean available) {
}
