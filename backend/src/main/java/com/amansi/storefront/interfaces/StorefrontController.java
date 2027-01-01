package com.amansi.storefront.interfaces;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.storefront.application.StorefrontService;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/storefront")
public class StorefrontController {

    private static final int MAX_PAGE_SIZE = 50;

    private final StorefrontService storefrontService;

    public StorefrontController(StorefrontService storefrontService) {
        this.storefrontService = storefrontService;
    }

    @GetMapping("/locations")
    public Page<StorefrontLocationResponse> locations(
            @RequestParam(required = false) @Nullable Double lat,
            @RequestParam(required = false) @Nullable Double lng,
            @RequestParam(required = false) @Nullable UUID categoryId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return storefrontService
            .listLocations(PinParameters.toGeoPoint(lat, lng), PageRequest.of(page, size, MAX_PAGE_SIZE), categoryId)
            .map(StorefrontLocationResponse::from);
    }

    @GetMapping("/locations/{locationId}/menu")
    public StorefrontMenuResponse menu(
            @PathVariable UUID locationId,
            @RequestParam(required = false) @Nullable Double lat,
            @RequestParam(required = false) @Nullable Double lng) {
        return StorefrontMenuResponse.from(
            storefrontService.menuOf(locationId, PinParameters.toGeoPoint(lat, lng), OptionalCustomer.id()));
    }
}
