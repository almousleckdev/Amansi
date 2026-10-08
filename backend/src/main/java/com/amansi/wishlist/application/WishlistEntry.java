package com.amansi.wishlist.application;

import com.amansi.storefront.application.StorefrontLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record WishlistEntry(
    UUID businessId, String displayName, @Nullable String logoUrl, Instant addedAt, @Nullable StorefrontLocation location) {

    public boolean available() {
        return location != null;
    }
}
