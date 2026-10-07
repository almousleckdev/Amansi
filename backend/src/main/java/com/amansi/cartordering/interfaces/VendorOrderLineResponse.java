package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.interfaces.CartPriceResponse;
import java.util.List;
import org.jspecify.annotations.Nullable;

public record VendorOrderLineResponse(
    String productName, @Nullable String imageUrl, List<VendorOrderOptionResponse> options, int quantity, CartPriceResponse unitPrice,
    CartPriceResponse lineTotal) {
}
