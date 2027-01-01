package com.amansi.storefront.interfaces;

import com.amansi.promotions.application.DishOffer;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record DishPromotionPriceResponse(StorefrontMenuPriceResponse price, String kind, long value, Instant until) {

    static DishPromotionPriceResponse from(DishOffer offer) {
        return new DishPromotionPriceResponse(
            StorefrontMenuPriceResponse.from(Money.of(offer.price(), CurrencyCode.XOF)), offer.kind(), offer.value(), offer.until());
    }

    static @Nullable DishPromotionPriceResponse ofNullable(@Nullable DishOffer offer) {
        return offer == null ? null : from(offer);
    }
}
