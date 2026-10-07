package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.domain.OrderDiscount;
import com.amansi.cartordering.interfaces.CartPriceResponse;

public record OrderDiscountResponse(String source, String label, String target, CartPriceResponse amount) {

    static OrderDiscountResponse from(OrderDiscount discount) {
        return new OrderDiscountResponse(discount.source().name(), discount.label(), discount.target().name(), CartPriceResponse.from(discount.amount()));
    }
}
