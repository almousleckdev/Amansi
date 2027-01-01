package com.amansi.storefront.application;

import com.amansi.platformadmin.application.CategoryRef;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.vendormanagement.application.PublicLocation;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class NewRestaurantService {

    private static final int MOST_SHOWN = 30;
    private static final double VERY_CLOSE_METERS = 2_000;

    private final StorefrontLocationQueryService locations;
    private final StorefrontService storefront;
    private final KnownRestaurants known;

    NewRestaurantService(StorefrontLocationQueryService locations, StorefrontService storefront, KnownRestaurants known) {
        this.locations = locations;
        this.storefront = storefront;
        this.known = known;
    }

    public List<NewRestaurant> near(@Nullable GeoPoint pin, @Nullable UUID customerId) {
        if (pin == null) {
            return List.of();
        }
        var places = locations.newNear(pin, MOST_SHOWN).stream().filter(NearbyOffers::takesOrdersHere).toList();
        var categoriesOf = locations.categoriesOf(places.stream().map(PublicLocation::businessId).toList());
        var liked = likedBy(customerId);
        return storefront.described(places).stream().map(location -> {
            var categories = categoriesOf.getOrDefault(location.location().businessId(), List.of());
            return newRestaurant(location, categories, categories.stream().filter(liked::contains).findFirst());
        }).toList();
    }

    private Set<CategoryRef> likedBy(@Nullable UUID customerId) {
        return locations.categoriesOf(known.of(customerId)).values().stream().flatMap(Collection::stream).collect(Collectors.toSet());
    }

    private static NewRestaurant newRestaurant(StorefrontLocation location, List<CategoryRef> categories, Optional<CategoryRef> liked) {
        var category = liked.or(() -> categories.stream().findFirst()).map(CategoryRef::name).orElse(null);
        return new NewRestaurant(location, category, liked.isPresent() ? NewRestaurantReason.LIKED_CATEGORY : reasonFrom(location.location()));
    }

    private static NewRestaurantReason reasonFrom(PublicLocation place) {
        return Objects.requireNonNull(place.distanceMeters()) <= VERY_CLOSE_METERS ? NewRestaurantReason.VERY_CLOSE : NewRestaurantReason.DELIVERS;
    }
}
