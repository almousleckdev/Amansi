package com.amansi.promotions.interfaces;

import com.amansi.promotions.application.OfferCatalogService;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/customer/offers")
public class CustomerOffersController {

    private static final int MAX_LOCATIONS = 50;

    private final OfferCatalogService service;

    public CustomerOffersController(OfferCatalogService service) {
        this.service = service;
    }

    @GetMapping
    public List<LocationOffersResponse> offers(@RequestParam List<UUID> locationIds) {
        if (locationIds.size() > MAX_LOCATIONS) {
            throw new IllegalArgumentException("ask for at most " + MAX_LOCATIONS + " locations at a time");
        }
        return service.forLocations(locationIds).stream().map(LocationOffersResponse::from).toList();
    }
}
