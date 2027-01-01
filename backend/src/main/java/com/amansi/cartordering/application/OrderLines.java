package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.OrderLine;
import com.amansi.cartordering.domain.OrderLineOption;

final class OrderLines {

    private OrderLines() {
    }

    static OrderLine of(LineView line) {
        return OrderLine.of(
            line.productId(), line.productName(), line.currentUnitPrice(), line.quantity(),
            line.options().stream()
                .map(option -> new OrderLineOption(option.id(), option.name(), option.priceDelta()))
                .toList(),
            line.imageUrl());
    }
}
