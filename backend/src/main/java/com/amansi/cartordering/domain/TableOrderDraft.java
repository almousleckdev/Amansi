package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record TableOrderDraft(
    PaymentMethod payment, Money total, List<OrderLine> lines, @Nullable String businessLogoUrl) {

    public TableOrderDraft {
        lines = List.copyOf(lines);
        if (lines.isEmpty()) {
            throw new IllegalArgumentException("an order needs at least one line");
        }
        var sum = lines.stream().map(OrderLine::lineTotal).reduce(Money.zero(total.currency()), Money::add);
        if (!sum.equals(total) || total.isZero()) {
            throw new IllegalArgumentException("the lines must add up to a total above zero");
        }
    }
}
