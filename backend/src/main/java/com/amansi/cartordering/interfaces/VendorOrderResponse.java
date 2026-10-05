package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorOrderDetail;
import com.amansi.cartordering.interfaces.CartResponse.Price;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record VendorOrderResponse(
    UUID id,
    String reference,
    String status,
    @Nullable String statusReason,
    Location location,
    Delivery delivery,
    List<Line> lines,
    Price subtotal,
    Instant placedAt,
    @Nullable Instant paidAt,
    @Nullable Instant acceptedAt,
    @Nullable Instant preparingAt,
    @Nullable Instant readyAt,
    @Nullable Instant deliveredAt,
    @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt,
    @Nullable Instant respondBy) {

    public record Location(UUID id, String name) {
    }

    public record Delivery(
        @Nullable String recipientName, @Nullable String recipientPhone, String landmark, @Nullable String street,
        @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails,
        @Nullable String note) {
    }

    public record Option(String name) {
    }

    public record Line(
        String productName, @Nullable String imageUrl, List<Option> options, int quantity, Price unitPrice,
        Price lineTotal) {
    }

    static VendorOrderResponse from(VendorOrderDetail detail) {
        var order = detail.order();
        var delivery = order.delivery();
        return new VendorOrderResponse(
            order.id(), order.reference(), order.status().name(), order.statusReason(),
            new Location(order.locationId(), order.locationName()),
            new Delivery(
                delivery.recipientName(), delivery.recipientPhone(), delivery.landmark(), delivery.street(),
                delivery.neighborhood(), delivery.city(), delivery.buildingDetails(), delivery.note()),
            order.lines().stream()
                .map(line -> new Line(
                    line.productName(), line.imageUrl(),
                    line.options().stream().map(option -> new Option(option.optionName())).toList(), line.quantity(), Price.from(line.unitPrice()), Price.from(line.lineTotal())))
                .toList(),
            Price.from(order.quote().subtotal()), order.placedAt(), order.paidAt(), order.acceptedAt(),
            order.preparingAt(), order.readyAt(), order.deliveredAt(), order.rejectedAt(), order.cancelledAt(), detail.respondBy());
    }
}
