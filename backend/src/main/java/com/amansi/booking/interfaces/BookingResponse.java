package com.amansi.booking.interfaces;

import com.amansi.booking.domain.Booking;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record BookingResponse(
    UUID id,
    UUID locationId,
    String locationName,
    String businessDisplayName,
    Instant startsAt,
    int partySize,
    String occasion,
    @Nullable String note,
    String contactPhone,
    String status,
    @Nullable String reason,
    boolean unanswered,
    boolean confirmedByCustomer,
    List<BookingItemResponse> items,
    List<BookingExtraResponse> extras,
    @Nullable UUID partyId,
    BookingPriceResponse estimatedTotal,
    @Nullable Instant respondedAt,
    Instant createdAt) {

    public static BookingResponse from(Booking booking) {
        return new BookingResponse(
            booking.id(), booking.locationId(), booking.locationName(), booking.businessDisplayName(),
            booking.startsAt(), booking.partySize(), booking.occasion().name(), booking.note(),
            booking.contactPhone().value(), booking.status().name(), booking.reason(), booking.unanswered(),
            booking.confirmedAt() != null,
            booking.items().stream().map(BookingItemResponse::from).toList(),
            BookingExtraResponse.listOf(booking.extras()), booking.partyId(), BookingPriceResponse.of(booking.estimatedTotal()),
            booking.respondedAt(), booking.createdAt());
    }
}
