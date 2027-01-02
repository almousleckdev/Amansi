package com.amansi.cartordering.interfaces;

import com.amansi.cartordering.application.CheckoutGift;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CheckoutGiftResponse(UUID productId, String dishName, String state, CartPriceResponse missingFood) {

    static @Nullable CheckoutGiftResponse from(@Nullable CheckoutGift gift) {
        return gift == null ? null : new CheckoutGiftResponse(
            gift.productId(), gift.dishName(), gift.state(), CartPriceResponse.from(gift.missingFood()));
    }
}
