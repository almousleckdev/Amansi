package com.amansi.storefront.interfaces;

import com.amansi.storefront.application.NearbyCampaign;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record NearbyCampaignResponse(
    UUID id, String headline, Instant until, int restaurantCount, List<PromotedDishResponse> dishes, List<PromotedPlaceResponse> wholeMenus) {

    static NearbyCampaignResponse from(NearbyCampaign nearby) {
        var campaign = nearby.campaign();
        return new NearbyCampaignResponse(
            campaign.id(), campaign.headline(), campaign.until(), nearby.restaurantCount(),
            nearby.dishes().stream().map(PromotedDishResponse::from).toList(),
            nearby.wholeMenus().stream().map(PromotedPlaceResponse::from).toList());
    }
}
