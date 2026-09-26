package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.UUID;

public class Order {

    private final UUID id;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private final String businessDisplayName;
    private final String locationName;
    private final String reference;
    private OrderStatus status;
    private final DeliveryAddress delivery;
    private final OrderQuote quote;
    private final List<OrderLine> lines;
    private final Instant placedAt;
    private @Nullable Instant cancelledAt;
    private Instant updatedAt;

    private Order(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote,
            List<OrderLine> lines, Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.businessDisplayName = businessDisplayName;
        this.locationName = locationName;
        this.reference = reference;
        this.status = status;
        this.delivery = delivery;
        this.quote = quote;
        this.lines = List.copyOf(lines);
        this.placedAt = placedAt;
        this.cancelledAt = cancelledAt;
        this.updatedAt = updatedAt;
    }

    public static Order place(OrderDraft draft, String reference, Instant now) {
        return new Order(
            UUID.randomUUID(), draft.customerId(), draft.businessId(), draft.locationId(),
            draft.businessDisplayName(), draft.locationName(), reference, OrderStatus.PLACED, draft.delivery(),
            draft.quote(), draft.lines(), now, null, now);
    }

    public static Order reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, String businessDisplayName,
            String locationName, String reference, OrderStatus status, DeliveryAddress delivery, OrderQuote quote,
            List<OrderLine> lines, Instant placedAt, @Nullable Instant cancelledAt, Instant updatedAt) {
        return new Order(
            id, customerId, businessId, locationId, businessDisplayName, locationName, reference, status, delivery,
            quote, lines, placedAt, cancelledAt, updatedAt);
    }

    public void cancel(Instant now) {
        if (status != OrderStatus.PLACED) {
            throw new ConflictException("only a placed order can be cancelled");
        }
        this.status = OrderStatus.CANCELLED;
        this.cancelledAt = now;
        this.updatedAt = now;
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

    public @Nullable Instant cancelledAt() {
        return cancelledAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
