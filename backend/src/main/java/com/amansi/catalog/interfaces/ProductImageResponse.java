package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.ProductImage;

import java.util.UUID;

public record ProductImageResponse(UUID id, String url) {

    public static ProductImageResponse from(ProductImage image) {
        return new ProductImageResponse(image.id(), image.url());
    }
}
