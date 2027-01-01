package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.LocationOffers;

import java.util.List;
import java.util.UUID;

public record LocationOffersResponse(UUID locationId, List<ActivePromotionResponse> promotions, List<CouponOfferResponse> coupons,
    List<DishPromotionResponse> dishPromotions) {

    static LocationOffersResponse from(LocationOffers offers) {
        return new LocationOffersResponse(
            offers.locationId(), offers.promotions().stream().map(ActivePromotionResponse::from).toList(),
            offers.coupons().stream().map(CouponOfferResponse::from).toList(),
            offers.dishPromotions().stream().map(DishPromotionResponse::from).toList());
    }
}
