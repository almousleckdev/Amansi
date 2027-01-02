package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

public record VisitMarks(@Nullable Rating food, @Nullable Rating service, @Nullable Rating atmosphere) {

    public static @Nullable VisitMarks of(
            @Nullable Integer food, @Nullable Integer service, @Nullable Integer atmosphere) {
        if (food == null && service == null && atmosphere == null) {
            return null;
        }
        return new VisitMarks(rating(food), rating(service), rating(atmosphere));
    }

    private static @Nullable Rating rating(@Nullable Integer value) {
        return value == null ? null : new Rating(value);
    }
}
