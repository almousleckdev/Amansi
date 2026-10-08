package com.amansi.storefront.application;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.vendormanagement.application.PublicLocation;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record StorefrontLocation(PublicLocation location, RatingSummary rating) {
}
