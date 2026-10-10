package com.amansi.footprint.application;

import com.amansi.storefront.application.StorefrontLocation;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record FootprintEntry(
    UUID businessId, String displayName, @Nullable String logoUrl, Instant lastViewedAt, @Nullable StorefrontLocation location) {

    public boolean available() {
        return location != null;
    }
}
