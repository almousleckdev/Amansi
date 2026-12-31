package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.Map;
import java.util.UUID;

public class Order {

    public static final int MIN_PREPARATION_MINUTES = 5;
    public static final int MAX_PREPARATION_MINUTES = 120;
    private static final int MAX_REASON_LENGTH = 200;

    private final UUID id;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private final String businessDisplayName;
    private final String locationName;
    private final @Nullable String businessLogoUrl;
    private final String reference;
    private OrderStatus status;
    private DeliveryAddress delivery;
    private final OrderQuote quote;
    private final List<OrderLine> lines;
    private final List<OrderDiscount> discounts;
    private final Instant placedAt;
    private @Nullable Instant paidAt;
    private @Nullable Instant acceptedAt;
    private @Nullable Integer preparationMinutes;
    private @Nullable Instant expediteRequestedAt;
    private @Nullable Instant preparingAt;
    private @Nullable Instant readyAt;
    private @Nullable Instant deliveredAt;
    private @Nullable Instant rejectedAt;
    private @Nullable Instant cancelledAt;
    private @Nullable CancelReason cancelReason;
    private @Nullable String statusReason;
    private Instant updatedAt;

    private Order(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, @Nullable String businessLogoUrl, String reference, OrderStatus status,
            DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines, Instant placedAt,
            @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
            @Nullable Instant readyAt, @Nullable Instant deliveredAt, @Nullable Instant rejectedAt,
            @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
            @Nullable Integer preparationMinutes, @Nullable Instant expediteRequestedAt, Instant updatedAt,
            List<OrderDiscount> discounts) {
        this.id = id;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.businessDisplayName = businessDisplayName;
        this.locationName = locationName;
        this.businessLogoUrl = businessLogoUrl;
        this.reference = reference;
        this.status = status;
        this.delivery = delivery;
        this.quote = quote;
        this.lines = List.copyOf(lines);
        this.discounts = List.copyOf(discounts);
        this.placedAt = placedAt;
        this.paidAt = paidAt;
        this.acceptedAt = acceptedAt;
        this.preparingAt = preparingAt;
        this.readyAt = readyAt;
        this.deliveredAt = deliveredAt;
        this.rejectedAt = rejectedAt;
        this.cancelledAt = cancelledAt;
        this.cancelReason = cancelReason;
        this.statusReason = statusReason;
        this.preparationMinutes = preparationMinutes;
        this.expediteRequestedAt = expediteRequestedAt;
        this.updatedAt = updatedAt;
    }

    public static Order place(OrderDraft draft, String reference, Instant now) {
        return new Order(
            UUID.randomUUID(), draft.customerId(), draft.businessId(), draft.locationId(),
            draft.businessDisplayName(), draft.locationName(), draft.businessLogoUrl(), reference,
            OrderStatus.PENDING_PAYMENT,
            draft.delivery(), draft.quote(), draft.lines(), now, null, null, null, null, null, null, null, null, null, null, null, now,
            draft.discounts());
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote,
            List<OrderLine> lines, Instant placedAt, @Nullable Instant paidAt, @Nullable Instant acceptedAt,
            @Nullable Instant preparingAt, @Nullable Instant readyAt, @Nullable Instant rejectedAt,
            @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
            Instant updatedAt) {
        return reconstitute(
            id, customerId, businessId, locationId, businessDisplayName, locationName, null, reference, status,
            delivery, quote, lines, placedAt, paidAt, acceptedAt, preparingAt, readyAt, null, rejectedAt,
            cancelledAt, cancelReason, statusReason, null, null, updatedAt);
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, @Nullable String businessLogoUrl, String reference, OrderStatus status,
            DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines, Instant placedAt,
            @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
            @Nullable Instant readyAt, @Nullable Instant deliveredAt, @Nullable Instant rejectedAt,
            @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
            @Nullable Integer preparationMinutes, @Nullable Instant expediteRequestedAt, Instant updatedAt) {
        return reconstitute(
            id, customerId, businessId, locationId, businessDisplayName, locationName, businessLogoUrl, reference,
            status, delivery, quote, lines, placedAt, paidAt, acceptedAt, preparingAt, readyAt, deliveredAt,
            rejectedAt, cancelledAt, cancelReason, statusReason, preparationMinutes, expediteRequestedAt, updatedAt, List.of());
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, @Nullable String businessLogoUrl, String reference, OrderStatus status,
            DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines, Instant placedAt,
            @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
            @Nullable Instant readyAt, @Nullable Instant deliveredAt, @Nullable Instant rejectedAt,
            @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
            @Nullable Integer preparationMinutes, @Nullable Instant expediteRequestedAt, Instant updatedAt,
            List<OrderDiscount> discounts) {
        return new Order(
            id, customerId, businessId, locationId, businessDisplayName, locationName, businessLogoUrl, reference,
            status, delivery, quote, lines, placedAt, paidAt, acceptedAt, preparingAt, readyAt, deliveredAt,
            rejectedAt, cancelledAt, cancelReason, statusReason, preparationMinutes, expediteRequestedAt, updatedAt, discounts);
    }

    public @Nullable Instant paymentDeadline(Duration window) {
        return status == OrderStatus.PENDING_PAYMENT ? placedAt.plus(window) : null;
    }

    public void markPaid(Instant now) {
        if (status != OrderStatus.PENDING_PAYMENT) {
            throw new ConflictException("this order cannot be paid");
        }
        this.status = OrderStatus.PLACED;
        this.paidAt = now;
        this.updatedAt = now;
    }

    public void cancel(Instant now, CancelReason reason) {
        if (!status.cancellableByCustomer()) {
            throw new ConflictException("this order can no longer be cancelled");
        }
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.cancelReason = reason;
        this.updatedAt = now;
    }

    public void cancelByCustomer(Instant now, String reason) {
        if (!status.cancellableByCustomer()) {
            throw new ConflictException("this order can no longer be cancelled");
        }
        var normalized = normalizedReason(reason);
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.cancelReason = CancelReason.CUSTOMER_REQUEST;
        this.statusReason = normalized;
        this.updatedAt = now;
    }

    public void accept(Instant now, int preparationMinutes) {
        requireStatus(OrderStatus.PLACED, "accepted");
        if (preparationMinutes < MIN_PREPARATION_MINUTES || preparationMinutes > MAX_PREPARATION_MINUTES) {
            throw new IllegalArgumentException(
                "preparation time must be between %d and %d minutes".formatted(
                    MIN_PREPARATION_MINUTES, MAX_PREPARATION_MINUTES));
        }
        this.status = OrderStatus.ACCEPTED;
        this.acceptedAt = now;
        this.preparationMinutes = preparationMinutes;
        this.updatedAt = now;
    }

    public boolean isFor(DeliveryAddress requestedDelivery, Money requestedTotal) {
        return delivery.equals(requestedDelivery) && quote.total().equals(requestedTotal);
    }

    public void requestExpedite(Instant now) {
        if (status != OrderStatus.ACCEPTED && status != OrderStatus.PREPARING) {
            throw new ConflictException(
                "the restaurant is not preparing this order", "ORDER_NOT_BEING_PREPARED", Map.of());
        }
        if (expediteRequestedAt != null) {
            return;
        }
        this.expediteRequestedAt = now;
        this.updatedAt = now;
    }

    public void changeDeliveryDetails(DeliveryDetails details, Instant now) {
        if (!status.allowsDeliveryDetailsChange()) {
            throw new ConflictException(
                "the delivery details can no longer be changed", "ORDER_DETAILS_LOCKED", Map.of());
        }
        this.delivery = new DeliveryAddress(
            delivery.pin(), details.landmark(), delivery.label(), details.note(), details.recipientName(),
            details.recipientPhone(), details.street(), details.neighborhood(), details.city(),
            details.buildingDetails());
        this.updatedAt = now;
    }

    public void reject(Instant now, String reason) {
        requireStatus(OrderStatus.PLACED, "rejected");
        var normalized = normalizedReason(reason);
        this.status = OrderStatus.REJECTED;
        this.rejectedAt = now;
        this.statusReason = normalized;
        this.updatedAt = now;
    }

    public void startPreparing(Instant now) {
        requireStatus(OrderStatus.ACCEPTED, "prepared");
        this.status = OrderStatus.PREPARING;
        this.preparingAt = now;
        this.updatedAt = now;
    }

    public void markReady(Instant now) {
        requireStatus(OrderStatus.PREPARING, "marked ready");
        this.status = OrderStatus.READY_FOR_PICKUP;
        this.readyAt = now;
        this.updatedAt = now;
    }

    public void markDelivered(Instant now) {
        requireStatus(OrderStatus.READY_FOR_PICKUP, "marked delivered");
        this.status = OrderStatus.DELIVERED;
        this.deliveredAt = now;
        this.updatedAt = now;
    }

    public void cancelByVendor(Instant now, String reason) {
        requireStatus(OrderStatus.ACCEPTED, "cancelled by the vendor");
        var normalized = normalizedReason(reason);
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.cancelReason = CancelReason.VENDOR_CANCELLED;
        this.statusReason = normalized;
        this.updatedAt = now;
    }

    private void requireStatus(OrderStatus expected, String action) {
        if (status != expected) {
            throw new ConflictException("this order cannot be " + action + " from its current status");
        }
    }

    private static String normalizedReason(String reason) {
        var trimmed = reason.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REASON_LENGTH) {
            throw new IllegalArgumentException("the reason must be 1 to " + MAX_REASON_LENGTH + " characters");
        }
        return trimmed;
    }

    public UUID id() {
        return id;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID businessId() {
        return businessId;
    }

    public UUID locationId() {
        return locationId;
    }

    public String businessDisplayName() {
        return businessDisplayName;
    }

    public @Nullable String businessLogoUrl() {
        return businessLogoUrl;
    }

    public String locationName() {
        return locationName;
    }

    public String reference() {
        return reference;
    }

    public OrderStatus status() {
        return status;
    }

    public DeliveryAddress delivery() {
        return delivery;
    }

    public List<OrderDiscount> discounts() {
        return discounts;
    }

    public OrderQuote quote() {
        return quote;
    }

    public List<OrderLine> lines() {
        return Collections.unmodifiableList(lines);
    }

    public Instant placedAt() {
        return placedAt;
    }

    public @Nullable Instant paidAt() {
        return paidAt;
    }

    public @Nullable CancelReason cancelReason() {
        return cancelReason;
    }

    public @Nullable Instant cancelledAt() {
        return cancelledAt;
    }

    public @Nullable Instant acceptedAt() {
        return acceptedAt;
    }

    public @Nullable Instant expediteRequestedAt() {
        return expediteRequestedAt;
    }

    public @Nullable Integer preparationMinutes() {
        return preparationMinutes;
    }

    public @Nullable Instant estimatedReadyAt() {
        return acceptedAt == null || preparationMinutes == null ? null : acceptedAt.plus(Duration.ofMinutes(preparationMinutes));
    }

    public @Nullable Instant preparingAt() {
        return preparingAt;
    }

    public @Nullable Instant readyAt() {
        return readyAt;
    }

    public @Nullable Instant deliveredAt() {
        return deliveredAt;
    }

    public @Nullable Instant rejectedAt() {
        return rejectedAt;
    }

    public @Nullable String statusReason() {
        return statusReason;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
