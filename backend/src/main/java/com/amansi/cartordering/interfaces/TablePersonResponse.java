package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TablePersonResponse(
    UUID id, @Nullable String name, @Nullable String avatarUrl, boolean me, boolean present, int dishes,
    CartPriceResponse dueInCash, CartPriceResponse paid, boolean canPay, @Nullable Instant cashAskedAt) {
}
