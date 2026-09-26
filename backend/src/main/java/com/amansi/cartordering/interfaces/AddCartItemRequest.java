package com.amansi.cartordering.interfaces;

import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record AddCartItemRequest(
    @NotNull UUID locationId,
    @NotNull UUID productId,
    @Nullable List<UUID> optionIds,
    @NotNull Integer quantity) {
}
