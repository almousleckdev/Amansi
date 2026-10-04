package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record OrderDraft(
    UUID customerId,
    UUID businessId,
    UUID locationId,
    String businessDisplayName,
    String locationName,
    DeliveryAddress delivery,
    OrderQuote quote,
    List<OrderLine> lines,
    @Nullable String businessLogoUrl) {

    public OrderDraft(
            UUID customerId, UUID businessId, UUID locationId, String businessDisplayName, String locationName,
            DeliveryAddress delivery, OrderQuote quote, List<OrderLine> lines) {
        this(customerId, businessId, locationId, businessDisplayName, locationName, delivery, quote, lines, null);
    }

    public OrderDraft {
        lines = List.copyOf(lines);
        if (lines.isEmpty()) {
            throw new IllegalArgumentException("an order needs at least one line");
        }
        var linesTotal = lines.stream()
            .map(OrderLine::lineTotal)
            .reduce(Money.zero(quote.subtotal().currency()), Money::add);
        if (!linesTotal.equals(quote.subtotal())) {
            throw new IllegalArgumentException("the lines must add up to the quoted subtotal");
        }
    }
}
