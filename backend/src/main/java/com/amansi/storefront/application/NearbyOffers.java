package com.amansi.storefront.application;

import com.amansi.catalog.application.PublicDish;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.promotions.application.DishOfferService;
import com.amansi.promotions.application.LocationDishes;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.PublicLocation;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@Component
class NearbyOffers {

    private static final PageRequest NEAREST = new PageRequest(0, 100);

    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final DishOfferService offers;

    NearbyOffers(StorefrontLocationQueryService locations, StorefrontMenuQueryService menus, DishOfferService offers) {
        this.locations = locations;
        this.menus = menus;
        this.offers = offers;
    }

    Map<UUID, PublicLocation> orderablePlaces(@Nullable GeoPoint pin) {
        var nearestOfBusiness = new LinkedHashMap<UUID, PublicLocation>();
        if (pin != null) {
            locations.list(pin, NEAREST).items().stream()
                .filter(NearbyOffers::takesOrdersHere)
                .forEach(place -> nearestOfBusiness.putIfAbsent(place.businessId(), place));
        }
        return nearestOfBusiness;
    }

    List<PromotedDish> dishesAt(Collection<PublicLocation> places, @Nullable UUID customerId) {
        var dishesOf = menus.dishesOf(places.stream().map(PublicLocation::businessId).toList()).stream()
            .collect(Collectors.groupingBy(PublicDish::businessId));
        var placeById = places.stream().collect(Collectors.toMap(PublicLocation::id, Function.identity()));
        var dishById = dishesOf.values().stream().flatMap(List::stream).collect(Collectors.toMap(PublicDish::id, Function.identity()));
        var asked = places.stream()
            .map(place -> new LocationDishes(
                place.businessId(), place.id(), dishesOf.getOrDefault(place.businessId(), List.of()).stream().map(NearbyOffers::orderedOnce).toList()))
            .toList();
        return offers.offersAt(asked, customerId).stream()
            .map(offer -> new PromotedDish(placeById.get(offer.locationId()), dishById.get(offer.productId()), offer))
            .toList();
    }

    static boolean takesOrdersHere(PublicLocation place) {
        return place.canOrder() && !Boolean.FALSE.equals(place.deliverable());
    }

    private static OrderedDish orderedOnce(PublicDish dish) {
        return new OrderedDish(dish.id(), dish.groupIds(), 1, dish.price().amountMinorUnits());
    }
}
