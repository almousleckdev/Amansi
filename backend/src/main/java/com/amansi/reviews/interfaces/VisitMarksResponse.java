package com.amansi.reviews.interfaces;

import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.VisitMarks;
import org.jspecify.annotations.Nullable;

public record VisitMarksResponse(@Nullable Integer food, @Nullable Integer service, @Nullable Integer atmosphere) {

    static @Nullable VisitMarksResponse from(@Nullable VisitMarks marks) {
        return marks == null ? null : new VisitMarksResponse(
            valueOf(marks.food()), valueOf(marks.service()), valueOf(marks.atmosphere()));
    }

    private static @Nullable Integer valueOf(@Nullable Rating rating) {
        return rating == null ? null : rating.value();
    }
}
