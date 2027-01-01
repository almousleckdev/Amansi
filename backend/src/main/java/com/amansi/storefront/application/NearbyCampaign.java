package com.amansi.storefront.application;

import com.amansi.promotions.application.LiveCampaign;

import java.util.List;

public record NearbyCampaign(LiveCampaign campaign, int restaurantCount, List<PromotedDish> dishes, List<PromotedPlace> wholeMenus) {
}
