package com.amansi.cartordering.interfaces;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record TableWaitingPersonResponse(UUID requestId, @Nullable String name, @Nullable String avatarUrl, Instant expiresAt) {
}
