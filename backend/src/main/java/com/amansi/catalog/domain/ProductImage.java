package com.amansi.catalog.domain;

import java.util.UUID;

public record ProductImage(UUID id, String url) {

    public static ProductImage of(String url) {
        return new ProductImage(UUID.randomUUID(), url);
    }
}
