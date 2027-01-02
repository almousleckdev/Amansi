package com.amansi.promotions.application;

import com.amansi.loyalty.application.LoyaltyGiftService;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.OfferedDish;
import com.amansi.promotions.domain.PricedOrder;
import com.amansi.promotions.domain.PricingContext;
import com.amansi.promotions.domain.PricingEngine;
import com.amansi.promotions.domain.PromotionRepository;
import com.amansi.promotions.domain.UsageRepository;
import com.amansi.vendormanagement.application.BookingLocationQueryService;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Locale;

@NamedInterface
@Service
public class PricingService {

    private final PromotionRepository promotions;
    private final CouponRepository coupons;
    private final UsageRepository usage;
    private final LoyaltyGiftService gifts;
    private final Clock clock;

    public PricingService(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions,
            @Qualifier("adminCouponRepository") CouponRepository coupons, UsageRepository usage, LoyaltyGiftService gifts,
            Clock clock) {
        this.promotions = promotions;
        this.coupons = coupons;
        this.usage = usage;
        this.gifts = gifts;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public PricedOrder price(PricingRequest request) {
        var now = clock.instant();
        var context = new PricingContext(
            request.customerId(), request.newCustomer(), request.businessId(), request.locationId(), request.dishes(),
            request.deliveryFee(), request.commission(), request.couponCodes(), now,
            BookingLocationQueryService.operatingZone());
        var live = promotions.liveAt(request.businessId(), request.locationId(), now);
        var codes = request.couponCodes().stream().map(code -> code.trim().toUpperCase(Locale.ROOT)).distinct().toList();
        var found = coupons.findByCodes(codes);
        var promotionUsage = usage.promotionUsage(live.stream().map(promotion -> promotion.id()).toList(), request.customerId());
        var couponUsage = usage.couponUsage(found.values().stream().map(Coupon::id).toList(), request.customerId());
        var gift = gifts.readyFor(request.customerId(), request.businessId())
            .map(ready -> new OfferedDish(ready.id(), ready.productId(), ready.dishName())).orElse(null);
        return PricingEngine.price(context, live, promotionUsage, found, couponUsage, gift);
    }
}
