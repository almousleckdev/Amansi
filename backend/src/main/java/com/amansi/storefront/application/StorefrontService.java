package com.amansi.storefront.application;

import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.application.ReviewQueryService;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;

import java.util.UUID;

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
        var page = locations.list(pin, pageRequest);
        var summaries = reviews.summariesOf(page.items().stream().map(PublicLocation::id).toList());
        return page.map(location ->
            new StorefrontLocation(location, summaries.getOrDefault(location.id(), RatingSummary.empty())));
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new StorefrontMenu(
            new StorefrontLocation(location, reviews.summaryOf(locationId)), menus.menuOf(location.businessId()));
    }

    public record StorefrontLocation(PublicLocation location, RatingSummary rating) {
    }

    public record StorefrontMenu(StorefrontLocation location, PublicMenu menu) {
    }
}
