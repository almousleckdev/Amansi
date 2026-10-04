package com.amansi.cartordering.domain;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.sharedkernel.ProductSpec;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collections;
import java.util.LinkedHashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;

public class Cart {

    private final UUID id;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private CartStatus status;
    private final List<CartLine> lines;
    private final Instant createdAt;
    private Instant updatedAt;

    private Cart(
            UUID id, UUID customerId, UUID businessId, UUID locationId, CartStatus status, List<CartLine> lines,
            Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.status = status;
        this.lines = new ArrayList<>(lines);
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Cart start(UUID customerId, UUID businessId, UUID locationId, Instant now) {
        return new Cart(UUID.randomUUID(), customerId, businessId, locationId, CartStatus.ACTIVE, List.of(), now, now);
    }

    public static Cart reconstitute(
            UUID id, UUID customerId, UUID businessId, UUID locationId, CartStatus status, List<CartLine> lines,
            Instant createdAt, Instant updatedAt) {
        return new Cart(id, customerId, businessId, locationId, status, lines, createdAt, updatedAt);
    }

    public CartLine addLine(
            UUID requestedLocationId, ProductSpec product, List<UUID> optionIds, int quantity, CartLimits limits,
            Instant now) {
        requireActive();
        if (!locationId.equals(requestedLocationId)) {
            throw new ConflictException("the cart belongs to another restaurant location; clear the cart first");
        }
        requireQuantity(quantity, limits);
        var chosen = distinct(optionIds);
        var unitPrice = product.unitPriceFor(chosen);
        var existing = lines.stream().filter(line -> line.hasSelection(product.productId(), chosen)).findFirst();
        if (existing.isPresent()) {
            var line = existing.get();
            var mergedQuantity = line.quantity() + quantity;
            requireQuantity(mergedQuantity, limits);
            line.changeQuantity(mergedQuantity, now);
            this.updatedAt = now;
            return line;
        }
        if (lines.size() >= limits.maxLines()) {
            throw new ConflictException("a cart may hold at most " + limits.maxLines() + " lines");
        }
        var line = CartLine.create(product.productId(), chosen, quantity, unitPrice, now);
        lines.add(line);
        this.updatedAt = now;
        return line;
    }

    public void changeQuantity(UUID lineId, int quantity, CartLimits limits, Instant now) {
        requireActive();
        var line = find(lineId);
        requireQuantity(quantity, limits);
        line.changeQuantity(quantity, now);
        this.updatedAt = now;
    }

    public void removeLine(UUID lineId, Instant now) {
        requireActive();
        var line = find(lineId);
        lines.remove(line);
        this.updatedAt = now;
        if (lines.isEmpty()) {
            abandon(now);
        }
    }

    public void abandon(Instant now) {
        this.status = CartStatus.ABANDONED;
        this.updatedAt = now;
    }

    public void markConverted(Instant now) {
        requireActive();
        this.status = CartStatus.CONVERTED;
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

    public CartStatus status() {
        return status;
    }

    public List<CartLine> lines() {
        return Collections.unmodifiableList(lines);
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    private void requireActive() {
        if (status != CartStatus.ACTIVE) {
            throw new DomainException("the cart is no longer active");
        }
    }

    private CartLine find(UUID lineId) {
        return lines.stream()
            .filter(line -> line.id().equals(lineId))
            .findFirst()
            .orElseThrow(() -> new ResourceNotFoundException("cart line not found"));
    }

    private static void requireQuantity(int quantity, CartLimits limits) {
        if (quantity < 1 || quantity > limits.maxQuantityPerLine()) {
            throw new IllegalArgumentException("quantity must be between 1 and " + limits.maxQuantityPerLine());
        }
    }

    private static Set<UUID> distinct(List<UUID> optionIds) {
        var distinct = new LinkedHashSet<>(optionIds);
        if (distinct.size() != optionIds.size()) {
            throw new IllegalArgumentException("the same option cannot be chosen twice");
        }
        return distinct;
    }
}
