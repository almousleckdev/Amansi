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
        var described = describe(page.items());
        return page.map(location -> described.get(location.id()));
    }

    public List<StorefrontLocation> locationsOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin) {
        return List.copyOf(describe(locations.findOfBusinesses(businessIds, pin)).values());
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new StorefrontMenu(
            new StorefrontLocation(location, reviews.summaryOf(locationId), List.of()), menus.menuOf(location.businessId()));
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
