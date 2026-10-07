package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.ArrivalEstimate;
import com.amansi.cartordering.domain.Order;
import com.amansi.cartordering.interfaces.CartPriceResponse;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record OrderResponse(
    UUID id,
    String reference,
    String status,
    OrderBusinessResponse business,
    OrderLocationResponse location,
    OrderDeliveryResponse delivery,
    List<OrderLineResponse> lines,
    CartPriceResponse subtotal,
    CartPriceResponse deliveryFee,
    CartPriceResponse commission,
    CartPriceResponse discount,
    List<OrderDiscountResponse> discounts,
    CartPriceResponse total,
    Instant placedAt,
    @Nullable Instant paidAt,
    @Nullable Instant acceptedAt,
    @Nullable Instant preparingAt,
    @Nullable Instant readyAt,
    @Nullable Instant deliveredAt,
    @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt,
    @Nullable String statusReason,
    @Nullable Instant paymentDeadline,
    @Nullable Integer preparationMinutes,
    @Nullable EstimatedArrivalResponse estimatedArrival,
    @Nullable Instant expediteRequestedAt) {

    public static OrderResponse from(Order order, Duration paymentWindow) {
        return from(order, paymentWindow, null);
    }

    public static OrderResponse from(Order order, Duration paymentWindow, @Nullable PublicLocation restaurant) {
        return from(order, paymentWindow, restaurant, null);
    }

    public static OrderResponse from(
            Order order, Duration paymentWindow, @Nullable PublicLocation restaurant,
            @Nullable ArrivalEstimate arrival) {
        var quote = order.quote();
        var delivery = order.delivery();
        return new OrderResponse(
            order.id(), order.reference(), order.status().name(),
            new OrderBusinessResponse(order.businessId(), order.businessDisplayName(), order.businessLogoUrl()),
            new OrderLocationResponse(
                order.locationId(), order.locationName(), restaurant == null ? null : restaurant.latitude(),
                restaurant == null ? null : restaurant.longitude(),
                restaurant == null ? null : restaurant.businessPhoneNumber()),
            new OrderDeliveryResponse(
                delivery.pin().latitude(), delivery.pin().longitude(), delivery.landmark(), delivery.label(),
                delivery.note(), quote.distanceMeters(), delivery.recipientName(), delivery.recipientPhone(),
                delivery.street(), delivery.neighborhood(), delivery.city(), delivery.buildingDetails()),
            order.lines().stream()
                .map(line -> new OrderLineResponse(
                    line.id(), line.productId(), line.productName(), line.imageUrl(),
                    line.options().stream()
                        .map(option -> new OrderOptionResponse(option.optionId(), option.optionName(), CartPriceResponse.from(option.priceDelta())))
                        .toList(),
                    line.quantity(), CartPriceResponse.from(line.unitPrice()), CartPriceResponse.from(line.lineTotal())))
                .toList(),
            CartPriceResponse.from(quote.subtotal()), CartPriceResponse.from(quote.deliveryFee()), CartPriceResponse.from(quote.commission()),
            CartPriceResponse.from(quote.discount()), order.discounts().stream().map(OrderDiscountResponse::from).toList(),
            CartPriceResponse.from(quote.total()), order.placedAt(), order.paidAt(),
            order.acceptedAt(), order.preparingAt(), order.readyAt(), order.deliveredAt(), order.rejectedAt(), order.cancelledAt(),
            order.statusReason(), order.paymentDeadline(paymentWindow), order.preparationMinutes(),
            EstimatedArrivalResponse.from(arrival), order.expediteRequestedAt());
    }
}
