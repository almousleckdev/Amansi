package com.amansi.storefront.interfaces;

import com.amansi.catalog.application.PublicProductPreview;

import java.util.UUID;

public record StorefrontPreviewProductResponse(UUID id, String name, StorefrontMenuPriceResponse price, String imageUrl) {

    static StorefrontPreviewProductResponse from(PublicProductPreview product) {
        return new StorefrontPreviewProductResponse(
            product.id(), product.name(), StorefrontMenuPriceResponse.from(product.price()), product.imageUrl());
    }
}
