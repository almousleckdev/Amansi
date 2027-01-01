package com.amansi.promotions.application;

import com.amansi.vendormanagement.application.BookingLocationQueryService;
import java.util.stream.Collectors;
import com.amansi.promotions.domain.Coupon;
import com.amansi.promotions.domain.CouponRepository;
import com.amansi.promotions.domain.LocationOwnership;
import com.amansi.promotions.domain.Promotion;
import com.amansi.promotions.domain.PromotionOwner;
import com.amansi.promotions.domain.PromotionRepository;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class OfferCatalogService {

    private final PromotionRepository promotions;
    private final CouponRepository coupons;
    private final LocationOwnership locations;
    private final Clock clock;

    public OfferCatalogService(
            @Qualifier("adminPromotionRepository") PromotionRepository promotions,
            @Qualifier("adminCouponRepository") CouponRepository coupons, LocationOwnership locations, Clock clock) {
        this.promotions = promotions;
        this.coupons = coupons;
        this.locations = locations;
        this.clock = clock;
    }

    public List<LocationOffers> forLocations(List<UUID> locationIds) {
        var businessOf = locations.businessesOf(locationIds);
        var now = clock.instant();
        var livePromotions = promotions.liveEverywhere(now).stream().collect(Collectors.partitioningBy(Promotion::isForEveryDishAllDay));
        var liveCoupons = coupons.liveListed(now);
        return locationIds.stream()
            .filter(businessOf::containsKey)
            .map(locationId -> {
                var businessId = businessOf.get(locationId);
                return new LocationOffers(
                    locationId,
                    livePromotions.get(true).stream().filter(promotion -> promotion.appliesTo(businessId, locationId)).toList(),
                    livePromotions.get(false).stream()
                        .filter(promotion -> promotion.appliesTo(businessId, locationId))
                        .map(promotion -> new DishPromotion(promotion, promotion.runsAt(now, BookingLocationQueryService.operatingZone())))
                        .toList(),
                    liveCoupons.stream()
                        .filter(coupon -> coupon.owner() == PromotionOwner.PLATFORM || businessId.equals(coupon.businessId()))
                        .toList());
            })
            .toList();
    }
}
