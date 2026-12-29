package com.amansi.catalog.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record PublicProductPreviewSnapshot(UUID businessId, UUID id, String name, Money price, String imageUrl) {
}
