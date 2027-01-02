package com.amansi.loyalty.interfaces;

import jakarta.validation.constraints.NotNull;

import java.util.UUID;

public record GiftDishReplacementRequest(@NotNull UUID productId, @NotNull UUID replacementId) {
}
