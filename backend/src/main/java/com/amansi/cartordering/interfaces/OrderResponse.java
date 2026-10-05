package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record OrderResponse(
    UUID id,
    String reference,
    String status,
    Business business,
    Location location,
    Delivery delivery,
    List<Line> lines,
    Price subtotal,
    Price deliveryFee,
    Price commission,
    Price total,
    Instant placedAt,
    @Nullable Instant paidAt,
    @Nullable Instant acceptedAt,
    @Nullable Instant preparingAt,
    @Nullable Instant readyAt,
    @Nullable Instant deliveredAt,
    @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt,
    @Nullable String statusReason,
    @Nullable Instant paymentDeadline) {

    public record Business(UUID id, String displayName, @Nullable String logoUrl) {
    }

    public record Location(
        UUID id, String name, @Nullable Double latitude, @Nullable Double longitude, @Nullable String phoneNumber) {
    }

    public record Delivery(
        double latitude, double longitude, String landmark, @Nullable String label, @Nullable String note,
        long distanceMeters, @Nullable String recipientName, @Nullable String recipientPhone,
        @Nullable String street, @Nullable String neighborhood, @Nullable String city,
        @Nullable String buildingDetails) {
    }

    public record Option(UUID id, String name, Price priceDelta) {
    }

    public record Line(
        UUID id, UUID productId, String productName, @Nullable String imageUrl, List<Option> options, int quantity,
        Price unitPrice, Price lineTotal) {
    }

    public static OrderResponse from(Order order, Duration paymentWindow) {
        return from(order, paymentWindow, null);
    }

    public static OrderResponse from(Order order, Duration paymentWindow, @Nullable PublicLocation restaurant) {
        var quote = order.quote();
        var delivery = order.delivery();
        return new OrderResponse(
            order.id(), order.reference(), order.status().name(),
            new Business(order.businessId(), order.businessDisplayName(), order.businessLogoUrl()),
            new Location(
                order.locationId(), order.locationName(), restaurant == null ? null : restaurant.latitude(),
                restaurant == null ? null : restaurant.longitude(),
                restaurant == null ? null : restaurant.businessPhoneNumber()),
            new Delivery(
                delivery.pin().latitude(), delivery.pin().longitude(), delivery.landmark(), delivery.label(),
                delivery.note(), quote.distanceMeters(), delivery.recipientName(), delivery.recipientPhone(),
                delivery.street(), delivery.neighborhood(), delivery.city(), delivery.buildingDetails()),
            order.lines().stream()
                .map(line -> new Line(
                    line.id(), line.productId(), line.productName(), line.imageUrl(),
                    line.options().stream()
                        .map(option -> new Option(option.optionId(), option.optionName(), Price.from(option.priceDelta())))
                        .toList(),
                    line.quantity(), Price.from(line.unitPrice()), Price.from(line.lineTotal())))
                .toList(),
            Price.from(quote.subtotal()), Price.from(quote.deliveryFee()), Price.from(quote.commission()),
            Price.from(quote.total()), order.placedAt(), order.paidAt(),
            order.acceptedAt(), order.preparingAt(), order.readyAt(), order.deliveredAt(), order.rejectedAt(), order.cancelledAt(),
            order.statusReason(), order.paymentDeadline(paymentWindow));
    }
}
