package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record ReviewSubject(@Nullable UUID orderId, @Nullable UUID visitId) {

    public ReviewSubject {
        if ((orderId == null) == (visitId == null)) {
            throw new IllegalArgumentException("a review is about one order or one visit");
        }
    }

    public static ReviewSubject order(UUID orderId) {
        return new ReviewSubject(orderId, null);
    }

    public static ReviewSubject visit(UUID visitId) {
        return new ReviewSubject(null, visitId);
    }

    public ReviewKind kind() {
        return visitId == null ? ReviewKind.DELIVERY : ReviewKind.ON_SITE;
    }
}
