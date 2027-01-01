package com.amansi.promotions.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record VendorOfferPaused(UUID businessId, VendorOfferKind kind, String offerName, String reason) {
}
