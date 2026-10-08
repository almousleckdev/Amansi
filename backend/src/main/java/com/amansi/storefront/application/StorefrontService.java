package com.amansi.storefront.application;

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
import java.util.List;
import java.util.UUID;

@NamedInterface
@Service
public class StorefrontService {

    private final StorefrontLocationQueryService locations;
    private final StorefrontMenuQueryService menus;
    private final ReviewQueryService reviews;

    public StorefrontService(
            StorefrontLocationQueryService locations, StorefrontMenuQueryService menus, ReviewQueryService reviews) {
        this.locations = locations;
        this.menus = menus;
        this.reviews = reviews;
    }

    public Page<StorefrontLocation> listLocations(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return listLocations(pin, pageRequest, null);
    }

    public Page<StorefrontLocation> listLocations(
            @Nullable GeoPoint pin, PageRequest pageRequest, @Nullable UUID categoryId) {
        var page = locations.list(pin, pageRequest, categoryId);
        var summaries = reviews.summariesOf(page.items().stream().map(PublicLocation::id).toList());
        return page.map(location ->
            new StorefrontLocation(location, summaries.getOrDefault(location.id(), RatingSummary.empty())));
    }

    public List<StorefrontLocation> locationsOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin) {
        var found = locations.findOfBusinesses(businessIds, pin);
        var summaries = reviews.summariesOf(found.stream().map(PublicLocation::id).toList());
        return found.stream()
            .map(location -> new StorefrontLocation(location, summaries.getOrDefault(location.id(), RatingSummary.empty())))
            .toList();
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new StorefrontMenu(
            new StorefrontLocation(location, reviews.summaryOf(locationId)), menus.menuOf(location.businessId()));
    }

}
