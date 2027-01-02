package com.amansi.reviews.interfaces;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record VisitReviewRequest(
    @NotNull @Min(1) @Max(5) Integer rating,
    @Nullable @Min(1) @Max(5) Integer foodRating,
    @Nullable @Min(1) @Max(5) Integer serviceRating,
    @Nullable @Min(1) @Max(5) Integer atmosphereRating,
    @Nullable @Size(max = 1000) String comment,
    @Nullable @Size(max = 4) List<@NotBlank @Size(max = 500) String> imageUrls) {
}
