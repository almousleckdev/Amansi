package com.amansi.storefront.application;

import com.amansi.catalog.application.StorefrontMenuQueryService;
import com.amansi.catalog.application.StorefrontMenuQueryService.PublicMenu;
import com.amansi.platform.api.ResourceNotFoundException;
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

    public StorefrontService(StorefrontLocationQueryService locations, StorefrontMenuQueryService menus) {
        this.locations = locations;
        this.menus = menus;
    }

    public Page<PublicLocation> listLocations(@Nullable GeoPoint pin, PageRequest pageRequest) {
        return locations.list(pin, pageRequest);
    }

    public StorefrontMenu menuOf(UUID locationId, @Nullable GeoPoint pin) {
        var location = locations.find(locationId, pin)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return new StorefrontMenu(location, menus.menuOf(location.businessId()));
    }

    public record StorefrontMenu(PublicLocation location, PublicMenu menu) {
    }
}
