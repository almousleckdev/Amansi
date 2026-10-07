package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.VendorOrderDetail;
import com.amansi.cartordering.interfaces.CartPriceResponse;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record VendorOrderResponse(
    UUID id,
    String reference,
    String status,
    @Nullable String statusReason,
    VendorOrderLocationResponse location,
    @Nullable VendorOrderCustomerResponse customer,
    VendorOrderDeliveryResponse delivery,
    List<VendorOrderLineResponse> lines,
    CartPriceResponse subtotal,
    CartPriceResponse discount,
    CartPriceResponse vendorFundedDiscount,
    List<OrderDiscountResponse> discounts,
    Instant placedAt,
    @Nullable Instant paidAt,
    @Nullable Instant acceptedAt,
    @Nullable Instant preparingAt,
    @Nullable Instant readyAt,
    @Nullable Instant deliveredAt,
    @Nullable Instant rejectedAt,
    @Nullable Instant cancelledAt,
    @Nullable Instant respondBy,
    @Nullable Integer preparationMinutes,
    @Nullable Instant expediteRequestedAt) {

    private static com.amansi.sharedkernel.Money vendorFunded(com.amansi.cartordering.domain.Order order) {
        return order.discounts().stream()
            .map(discount -> discount.vendorFunded())
            .reduce(com.amansi.sharedkernel.Money.zero(order.quote().subtotal().currency()), com.amansi.sharedkernel.Money::add);
    }

    static VendorOrderResponse from(VendorOrderDetail detail) {
        var order = detail.order();
        var delivery = order.delivery();
        return new VendorOrderResponse(
            order.id(), order.reference(), order.status().name(), order.statusReason(),
            new VendorOrderLocationResponse(order.locationId(), order.locationName()),
            detail.customer() == null ? null : new VendorOrderCustomerResponse(detail.customer().name(), detail.customer().avatarUrl()),
            new VendorOrderDeliveryResponse(
                delivery.label(), delivery.recipientName(), delivery.recipientPhone(), delivery.landmark(), delivery.street(),
                delivery.neighborhood(), delivery.city(), delivery.buildingDetails(), delivery.note()),
            order.lines().stream()
                .map(line -> new VendorOrderLineResponse(
                    line.productName(), line.imageUrl(),
                    line.options().stream().map(option -> new VendorOrderOptionResponse(option.optionName())).toList(), line.quantity(), CartPriceResponse.from(line.unitPrice()), CartPriceResponse.from(line.lineTotal())))
                .toList(),
            CartPriceResponse.from(order.quote().subtotal()), CartPriceResponse.from(order.quote().discount()),
            CartPriceResponse.from(vendorFunded(order)), order.discounts().stream().map(OrderDiscountResponse::from).toList(), order.placedAt(), order.paidAt(), order.acceptedAt(),
            order.preparingAt(), order.readyAt(), order.deliveredAt(), order.rejectedAt(), order.cancelledAt(), detail.respondBy(),
            order.preparationMinutes(), order.expediteRequestedAt());
    }
}
