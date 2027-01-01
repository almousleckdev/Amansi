package com.amansi.promotions.application;

import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.Promotion;

import java.util.List;
import java.util.UUID;

public record LocationOffers(UUID locationId, List<Promotion> promotions, List<DishPromotion> dishPromotions, List<Coupon> coupons) {
}
