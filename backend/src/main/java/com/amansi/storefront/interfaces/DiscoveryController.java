package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.NearbyCampaignService;
import com.amansi.storefront.application.NearbyPromotionService;
import com.amansi.storefront.application.NewRestaurantService;
import org.jspecify.annotations.Nullable;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1/customer/storefront")
public class DiscoveryController {

    private final NearbyPromotionService promotions;
    private final NewRestaurantService newRestaurants;
    private final NearbyCampaignService campaigns;

    public DiscoveryController(
            NearbyPromotionService promotions, NewRestaurantService newRestaurants, NearbyCampaignService campaigns) {
        this.promotions = promotions;
        this.newRestaurants = newRestaurants;
        this.campaigns = campaigns;
    }

    @GetMapping("/promotions")
    public NearbyPromotionsResponse promotions(
            @RequestParam(required = false) @Nullable Double lat, @RequestParam(required = false) @Nullable Double lng) {
        return NearbyPromotionsResponse.from(promotions.near(PinParameters.toGeoPoint(lat, lng), OptionalCustomer.id()));
    }

    @GetMapping("/new-restaurants")
    public List<NewRestaurantResponse> newRestaurants(
            @RequestParam(required = false) @Nullable Double lat, @RequestParam(required = false) @Nullable Double lng) {
        return newRestaurants.near(PinParameters.toGeoPoint(lat, lng), OptionalCustomer.id()).stream().map(NewRestaurantResponse::from).toList();
    }

    @GetMapping("/campaigns")
    public List<NearbyCampaignResponse> campaigns(
            @RequestParam(required = false) @Nullable Double lat, @RequestParam(required = false) @Nullable Double lng) {
        return campaigns.near(PinParameters.toGeoPoint(lat, lng), OptionalCustomer.id()).stream().map(NearbyCampaignResponse::from).toList();
    }
}
