package com.amansi.booking.domain;

import com.amansi.sharedkernel.Money;

import java.util.List;
import java.util.UUID;

public record BookingItem(UUID productId, String productName, Money unitPrice, int quantity, List<ChosenOption> options) {

    public static final int MAX_QUANTITY = 20;

    public BookingItem {
        if (quantity < 1 || quantity > MAX_QUANTITY) {
            throw new IllegalArgumentException("a dish quantity must be between 1 and " + MAX_QUANTITY);
        }
        options = List.copyOf(options);
    }

    public Money lineTotal() {
        return unitPrice.times(quantity);
    }

    public record ChosenOption(UUID optionId, String name, Money priceDelta) {
    }
}
