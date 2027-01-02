package com.amansi.reviews.application;

import com.amansi.reviews.domain.RestaurantVisit;
import org.jspecify.annotations.Nullable;

public record VisitToReview(RestaurantVisit visit, @Nullable String restaurantLogoUrl) {
}
