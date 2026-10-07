package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.interfaces.CartPriceResponse;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record OrderLineResponse(
    UUID id, UUID productId, String productName, @Nullable String imageUrl, List<OrderOptionResponse> options, int quantity,
    CartPriceResponse unitPrice, CartPriceResponse lineTotal) {
}
