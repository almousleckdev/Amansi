package com.amansi.reviews.application;

import com.amansi.reviews.domain.Review;
import org.jspecify.annotations.Nullable;

public record MyReview(
    Review review, String restaurantName, @Nullable String restaurantLogoUrl, @Nullable String driverName,
    @Nullable String driverPhotoUrl) {
}
