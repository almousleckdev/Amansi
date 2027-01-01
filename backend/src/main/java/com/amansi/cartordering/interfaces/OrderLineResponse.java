package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.OrderLine;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.UUID;

public record OrderLineResponse(
    UUID id, UUID productId, String productName, @Nullable String imageUrl, List<OrderOptionResponse> options, int quantity,
    CartPriceResponse unitPrice, CartPriceResponse lineTotal) {

    static List<OrderLineResponse> listOf(List<OrderLine> lines) {
        return lines.stream().map(OrderLineResponse::from).toList();
    }

    private static OrderLineResponse from(OrderLine line) {
        return new OrderLineResponse(
            line.id(), line.productId(), line.productName(), line.imageUrl(),
            line.options().stream()
                .map(option -> new OrderOptionResponse(
                    option.optionId(), option.optionName(), CartPriceResponse.from(option.priceDelta())))
                .toList(),
            line.quantity(), CartPriceResponse.from(line.unitPrice()), CartPriceResponse.from(line.lineTotal()));
    }
}
