package com.amansi.storefront.application;

import java.util.UUID;
import java.util.Map;
import com.amansi.promotions.application.DishOffer;
import com.amansi.catalog.application.PublicMenu;

public record StorefrontMenu(StorefrontLocation location, PublicMenu menu, Map<UUID, DishOffer> offers) {
}
