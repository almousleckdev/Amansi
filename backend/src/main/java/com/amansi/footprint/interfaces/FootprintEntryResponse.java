package com.amansi.footprint.interfaces;

import com.amansi.footprint.application.FootprintEntry;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record FootprintEntryResponse(
    UUID businessId,
    @Nullable UUID locationId,
    String displayName,
    @Nullable String logoUrl,
    @Nullable String coverImageUrl,
    @Nullable String address,
    boolean available,
    @Nullable String availability,
    boolean canOrder,
    @Nullable Double distanceMeters,
    @Nullable Double ratingAverage,
    long ratingCount,
    Instant lastViewedAt) {

    static FootprintEntryResponse from(FootprintEntry entry) {
        var found = entry.location();
        if (found == null) {
            return new FootprintEntryResponse(
                entry.businessId(), null, entry.displayName(), entry.logoUrl(), null, null, false, null, false, null, null, 0,
                entry.lastViewedAt());
        }
        var location = found.location();
        var rating = found.rating();
        return new FootprintEntryResponse(
            entry.businessId(), location.id(), entry.displayName(), entry.logoUrl(), location.businessCoverImageUrl(),
            location.address(), true, location.availability(), location.canOrder(), location.distanceMeters(),
            rating.count() == 0 ? null : rating.average(), rating.count(), entry.lastViewedAt());
    }
}
