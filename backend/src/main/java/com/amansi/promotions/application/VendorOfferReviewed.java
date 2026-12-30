package com.amansi.promotions.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record VendorOfferReviewed(
    UUID businessId, VendorOfferKind kind, String offerName, boolean approved, @Nullable String reason) {
}
