package com.amansi.storefront.application;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.promotions.application.RunningPromotion;
import com.amansi.promotions.application.RunningPromotionQuery;
import com.amansi.storefront.domain.NewsHistory;
import com.amansi.storefront.domain.NewsKind;
import com.amansi.vendormanagement.application.PublicLocation;
import org.springframework.stereotype.Component;

import java.time.Instant;
import java.time.ZoneId;
import java.util.Comparator;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Component
class NewsFinder {

    private final NearbyOffers offers;
    private final KnownRestaurants known;
    private final RunningPromotionQuery promotions;

    NewsFinder(NearbyOffers offers, KnownRestaurants known, RunningPromotionQuery promotions) {
        this.offers = offers;
        this.known = known;
        this.promotions = promotions;
    }

    Optional<FoundNews> find(UUID customerId, GeoPoint pin, NewsHistory history, Instant now, ZoneId zone) {
        var opening = history.allows(NewsKind.OPENING, now, zone);
        var promotion = history.allows(NewsKind.PROMOTION, now, zone);
        if (!opening && !promotion) {
            return Optional.empty();
        }
        var places = offers.orderablePlaces(pin);
        var knownToCustomer = known.of(customerId);
        var opened = opening ? newRestaurantIn(places, knownToCustomer, history) : Optional.<FoundNews>empty();
        return opened.or(() -> promotion ? promotionIn(places, knownToCustomer, history, customerId) : Optional.empty());
    }

    private static Optional<FoundNews> newRestaurantIn(Map<UUID, PublicLocation> places, Set<UUID> known, NewsHistory history) {
        return places.values().stream()
            .filter(place -> place.newSince() != null && !known.contains(place.businessId()) && !history.alreadyTold(place.businessId()))
            .findFirst()
            .map(place -> new FoundNews(NewsKind.OPENING, place.businessId(), place, null));
    }

    private Optional<FoundNews> promotionIn(
            Map<UUID, PublicLocation> places, Set<UUID> known, NewsHistory history, UUID customerId) {
        var locationOf = places.values().stream().collect(Collectors.toMap(PublicLocation::businessId, PublicLocation::id));
        var nearestFirst = places.keySet().stream().toList();
        return promotions.openTo(customerId, locationOf).stream()
            .filter(promotion -> !history.alreadyTold(promotion.id()))
            .min(Comparator
                .comparing((RunningPromotion promotion) -> !known.contains(promotion.businessId()))
                .thenComparing(promotion -> nearestFirst.indexOf(promotion.businessId()))
                .thenComparing(RunningPromotion::id))
            .map(promotion -> new FoundNews(
                NewsKind.PROMOTION, promotion.id(), places.get(promotion.businessId()), promotion.name()));
    }
}
