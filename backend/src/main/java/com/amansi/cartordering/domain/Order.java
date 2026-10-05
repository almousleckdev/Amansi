package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Duration;
import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

public class Order {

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
    private final DeliveryAddress delivery;
    private final OrderQuote quote;
    private final List<OrderLine> lines;
    private final Instant placedAt;
    private @Nullable Instant paidAt;
    private @Nullable Instant acceptedAt;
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
            Instant updatedAt) {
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
        this.updatedAt = updatedAt;
    }

    public static Order place(OrderDraft draft, String reference, Instant now) {
        return new Order(
            UUID.randomUUID(), draft.customerId(), draft.businessId(), draft.locationId(),
            draft.businessDisplayName(), draft.locationName(), draft.businessLogoUrl(), reference,
            OrderStatus.PENDING_PAYMENT,
            draft.delivery(), draft.quote(), draft.lines(), now, null, null, null, null, null, null, null, null, null, now);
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
            cancelledAt, cancelReason, statusReason, updatedAt);
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, @Nullable String businessLogoUrl, String reference, OrderStatus status,
            DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines, Instant placedAt,
            @Nullable Instant paidAt, @Nullable Instant acceptedAt, @Nullable Instant preparingAt,
            @Nullable Instant readyAt, @Nullable Instant deliveredAt, @Nullable Instant rejectedAt,
            @Nullable Instant cancelledAt, @Nullable CancelReason cancelReason, @Nullable String statusReason,
            Instant updatedAt) {
        return new Order(
            id, customerId, businessId, locationId, businessDisplayName, locationName, businessLogoUrl, reference,
            status, delivery, quote, lines, placedAt, paidAt, acceptedAt, preparingAt, readyAt, deliveredAt,
            rejectedAt, cancelledAt, cancelReason, statusReason, updatedAt);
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
        if (status != OrderStatus.PENDING_PAYMENT && status != OrderStatus.PLACED) {
            throw new ConflictException("this order can no longer be cancelled");
        }
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.cancelReason = reason;
        this.updatedAt = now;
    }

    public void accept(Instant now) {
        requireStatus(OrderStatus.PLACED, "accepted");
        this.status = OrderStatus.ACCEPTED;
        this.acceptedAt = now;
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
