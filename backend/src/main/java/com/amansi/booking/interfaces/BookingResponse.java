package com.amansi.booking.interfaces;

import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.BookingItem;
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
    List<Item> items,
    Price estimatedTotal,
    @Nullable Instant respondedAt,
    Instant createdAt) {

    public record Price(long amountMinorUnits, String currency) {

        static Price of(com.amansi.sharedkernel.Money money) {
            return new Price(money.amountMinorUnits(), money.currency().name());
        }
    }

    public record Option(UUID id, String name) {
    }

    public record Item(
        UUID productId, String productName, @Nullable String imageUrl, List<Option> options, int quantity,
        Price unitPrice, Price lineTotal) {

        static Item from(BookingItem item) {
            return new Item(
                item.productId(), item.productName(), item.imageUrl(),
                item.options().stream().map(option -> new Option(option.optionId(), option.name())).toList(),
                item.quantity(), Price.of(item.unitPrice()), Price.of(item.lineTotal()));
        }
    }

    public static BookingResponse from(Booking booking) {
        return new BookingResponse(
            booking.id(), booking.locationId(), booking.locationName(), booking.businessDisplayName(),
            booking.startsAt(), booking.partySize(), booking.occasion().name(), booking.note(),
            booking.contactPhone().value(), booking.status().name(), booking.reason(),
            booking.items().stream().map(Item::from).toList(), Price.of(booking.estimatedTotal()),
            booking.respondedAt(), booking.createdAt());
    }
}
