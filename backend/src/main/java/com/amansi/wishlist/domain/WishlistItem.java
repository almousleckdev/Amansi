package com.amansi.wishlist.domain;

import java.time.Instant;
import java.util.UUID;

public record WishlistItem(UUID customerId, UUID businessId, Instant createdAt) {
}
