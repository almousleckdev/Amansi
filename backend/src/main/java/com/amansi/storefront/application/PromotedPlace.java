package com.amansi.storefront.application;

import com.amansi.promotions.application.WholeMenuOffer;
import com.amansi.vendormanagement.application.PublicLocation;

public record PromotedPlace(PublicLocation place, WholeMenuOffer offer) {
}
