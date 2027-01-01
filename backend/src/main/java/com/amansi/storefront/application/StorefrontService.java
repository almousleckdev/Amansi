package com.amansi.storefront.application;

import java.util.function.Function;
import com.amansi.promotions.domain.OrderedDish;
import com.amansi.promotions.application.LocationDishes;
import com.amansi.promotions.application.DishOfferService;
import com.amansi.promotions.application.DishOffer;
import com.amansi.catalog.application.PublicMenu;
import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.application.ReviewQueryService;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;

import java.util.Collection;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class StorefrontService {

    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final ReviewQueryService reviews;
    private final DishOfferService offers;

    public StorefrontService(
            StorefrontLocationQueryService locations, StorefrontMenuQueryService menus, ReviewQueryService reviews,
            DishOfferService offers) {
        this.locations = locations;
        this.menus = menus;
        this.reviews = reviews;
        this.offers = offers;
    }

    public Page<StorefrontLocation> listLocations(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return listLocations(pin, pageRequest, null);
    }

    public Page<StorefrontLocation> listLocations(
            @Nullable GeoPoint pin, PageRequest pageRequest, @Nullable UUID categoryId) {
        var page = locations.list(pin, pageRequest, categoryId);
        var described = describe(page.items());
        return page.map(location -> described.get(location.id()));
    }

    public List<StorefrontLocation> locationsOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin) {
        return described(locations.findOfBusinesses(businessIds, pin));
    }

    List<StorefrontLocation> described(List<PublicLocation> found) {
        return List.copyOf(describe(found).values());
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin, @Nullable UUID customerId) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        var menu = menus.menuOf(location.businessId());
        return new StorefrontMenu(
            new StorefrontLocation(location, reviews.summaryOf(locationId), List.of()), menu, offersOn(location, menu, customerId));
    }

    private Map<UUID, DishOffer> offersOn(PublicLocation location, PublicMenu menu, @Nullable UUID customerId) {
        var dishes = menu.productsById().values().stream()
            .map(product -> new OrderedDish(product.id(), menu.groupIdsOf(product.id()), 1, product.price().amountMinorUnits()))
            .toList();
        return offers.offersAt(List.of(new LocationDishes(location.businessId(), location.id(), dishes)), customerId).stream()
            .collect(Collectors.toMap(DishOffer::productId, Function.identity()));
    }

    private Map<UUID, StorefrontLocation> describe(List<PublicLocation> found) {
        var summaries = reviews.summariesOf(found.stream().map(PublicLocation::id).toList());
        var previews = menus.previewsOf(found.stream().map(PublicLocation::businessId).collect(Collectors.toSet()));
        var described = new LinkedHashMap<UUID, StorefrontLocation>();
        for (var location : found) {
            described.put(location.id(), new StorefrontLocation(
                location, summaries.getOrDefault(location.id(), RatingSummary.empty()),
                previews.getOrDefault(location.businessId(), List.of())));
        }
        return described;
    }
}
