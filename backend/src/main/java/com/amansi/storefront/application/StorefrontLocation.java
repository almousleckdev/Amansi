package com.amansi.storefront.application;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.vendormanagement.application.PublicLocation;

public record StorefrontLocation(PublicLocation location, RatingSummary rating) {
}
