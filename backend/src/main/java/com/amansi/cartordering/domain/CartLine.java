package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public class CartLine {

    private final UUID id;
    private final UUID productId;
    private final Set<UUID> optionIds;
    private int quantity;
    private final Money unitPrice;
    private final Instant createdAt;
    private Instant updatedAt;

    private CartLine(
            UUID id, UUID productId, Set<UUID> optionIds, int quantity, Money unitPrice, Instant createdAt,
            Instant updatedAt) {
        this.id = id;
        this.productId = productId;
        this.optionIds = Set.copyOf(optionIds);
        this.quantity = quantity;
        this.unitPrice = unitPrice;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    static CartLine create(UUID productId, Set<UUID> optionIds, int quantity, Money unitPrice, Instant now) {
        return new CartLine(UUID.randomUUID(), productId, optionIds, quantity, unitPrice, now, now);
    }

    public static CartLine reconstitute(
            UUID id, UUID productId, Set<UUID> optionIds, int quantity, Money unitPrice, Instant createdAt,
            Instant updatedAt) {
        return new CartLine(id, productId, optionIds, quantity, unitPrice, createdAt, updatedAt);
    }

    boolean hasSelection(UUID candidateProductId, Set<UUID> candidateOptionIds) {
        return productId.equals(candidateProductId) && optionIds.equals(candidateOptionIds);
    }

    void changeQuantity(int newQuantity, Instant now) {
        this.quantity = newQuantity;
        this.updatedAt = now;
    }

    public UUID id() {
        return id;
    }

    public UUID productId() {
        return productId;
    }

    public Set<UUID> optionIds() {
        return optionIds;
    }

    public int quantity() {
        return quantity;
    }

    public Money unitPrice() {
        return unitPrice;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }
}
