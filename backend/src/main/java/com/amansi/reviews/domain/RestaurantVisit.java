package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

public record RestaurantVisit(
    UUID id, UUID customerId, UUID businessId, UUID locationId, String businessName, @Nullable UUID tableVisitId,
    @Nullable UUID bookingId, Instant startedAt, Instant endedAt, boolean leftUnpaid) {

    public static final Duration REVIEWABLE_FOR = Duration.ofDays(14);

    public Instant reviewableUntil() {
        return endedAt.plus(REVIEWABLE_FOR);
    }

    public boolean isReviewableAt(Instant now) {
        return !leftUnpaid && !now.isBefore(endedAt) && now.isBefore(reviewableUntil());
    }

    public RestaurantVisit atTheTable(UUID visitId, Instant openedAt, Instant closedAt, boolean unpaid) {
        var start = openedAt.isBefore(startedAt) ? openedAt : startedAt;
        return new RestaurantVisit(
            id, customerId, businessId, locationId, businessName, visitId, bookingId, start, closedAt, unpaid);
    }

    public RestaurantVisit booked(UUID booking, Instant from, Instant until) {
        var start = from.isBefore(startedAt) ? from : startedAt;
        var end = tableVisitId != null ? endedAt : until.isBefore(start) ? start : until;
        return new RestaurantVisit(
            id, customerId, businessId, locationId, businessName, tableVisitId, booking, start, end, leftUnpaid);
    }

    public RestaurantVisit withoutBooking() {
        return new RestaurantVisit(
            id, customerId, businessId, locationId, businessName, tableVisitId, null, startedAt, endedAt, leftUnpaid);
    }
}
