package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.UUID;

public record OrderLine(
    UUID id, UUID productId, String productName, Money unitPrice, int quantity, Money lineTotal,
    List<OrderLineOption> options) {

    public OrderLine {
        options = List.copyOf(options);
        if (quantity < 1) {
            throw new IllegalArgumentException("quantity must be at least 1");
        }
        if (!lineTotal.equals(unitPrice.times(quantity))) {
            throw new IllegalArgumentException("the line total must be the unit price times the quantity");
        }
    }

    public static OrderLine of(
            UUID productId, String productName, Money unitPrice, int quantity, List<OrderLineOption> options) {
        return new OrderLine(
            UUID.randomUUID(), productId, productName, unitPrice, quantity, unitPrice.times(quantity), options);
    }
}
