package com.amansi.storefront.application;

import com.amansi.catalog.application.PublicProductPreview;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.vendormanagement.application.PublicLocation;
import org.springframework.modulith.NamedInterface;

import java.util.List;

@NamedInterface
public record StorefrontLocation(PublicLocation location, RatingSummary rating, List<PublicProductPreview> previews) {
}
