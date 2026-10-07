package com.amansi.reviews.interfaces;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.List;

public record ReviewRequest(
    @NotNull @Min(1) @Max(5) Integer rating,
    @Nullable @Size(max = 1000) String comment,
    @Nullable @Min(1) @Max(5) Integer driverRating,
    @Nullable @Size(max = 1000) String driverComment,
    @Nullable @Size(max = 4) List<@NotBlank @Size(max = 500) String> imageUrls) {
}
