package com.amansi.cartordering.application;

import com.amansi.sharedkernel.Money;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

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
