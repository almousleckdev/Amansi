package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record OrderLine(
    UUID id, UUID productId, String productName, Money unitPrice, int quantity, Money lineTotal,
    List<OrderLineOption> options, @Nullable String imageUrl, Money discount, @Nullable UUID promotionId) {

    public OrderLine {
        options = List.copyOf(options);
        if (quantity < 1) {
            throw new IllegalArgumentException("quantity must be at least 1");
        }
        if (!lineTotal.equals(unitPrice.times(quantity))) {
            throw new IllegalArgumentException("the line total must be the unit price times the quantity");
        }
        if (discount.amountMinorUnits() > lineTotal.amountMinorUnits() || discount.isZero() != (promotionId == null)) {
            throw new IllegalArgumentException("a line discount comes from a promotion and never exceeds the line");
        }
    }

    public OrderLine(
            UUID id, UUID productId, String productName, Money unitPrice, int quantity, Money lineTotal,
            List<OrderLineOption> options) {
        this(id, productId, productName, unitPrice, quantity, lineTotal, options, null, Money.zero(lineTotal.currency()), null);
    }

    public static OrderLine of(
            UUID productId, String productName, Money unitPrice, int quantity, List<OrderLineOption> options) {
        return of(productId, productName, unitPrice, quantity, options, null);
    }

    public static OrderLine of(
            UUID productId, String productName, Money unitPrice, int quantity, List<OrderLineOption> options,
            @Nullable String imageUrl) {
        return new OrderLine(
            UUID.randomUUID(), productId, productName, unitPrice, quantity, unitPrice.times(quantity), options,
            imageUrl, Money.zero(unitPrice.currency()), null);
    }

    public OrderLine discountedBy(UUID givingPromotionId, long amountMinorUnits) {
        return new OrderLine(
            id, productId, productName, unitPrice, quantity, lineTotal, options, imageUrl,
            Money.of(amountMinorUnits, lineTotal.currency()), givingPromotionId);
    }
}
