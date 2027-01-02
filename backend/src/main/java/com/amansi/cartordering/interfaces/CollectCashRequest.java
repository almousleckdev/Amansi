package com.amansi.cartordering.interfaces;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CollectCashRequest(
    @NotNull @Valid ExpectedTotal amount, @Nullable @Valid ExpectedTotal tendered, @NotNull UUID requestId,
    @Nullable UUID personId) {
}
