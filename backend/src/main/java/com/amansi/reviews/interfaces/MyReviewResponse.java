package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.MyReview;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record MyReviewResponse(
    UUID id,
    UUID orderId,
    String restaurantName,
    @Nullable String restaurantLogoUrl,
    int rating,
    @Nullable String comment,
    @Nullable String driverName,
    @Nullable String driverPhotoUrl,
    @Nullable Integer driverRating,
    @Nullable String driverComment,
    List<String> imageUrls,
    Instant createdAt) {

    static MyReviewResponse from(MyReview mine) {
        var review = mine.review();
        var driver = review.driverFeedback();
        return new MyReviewResponse(
            review.id(), review.orderId(), mine.restaurantName(), mine.restaurantLogoUrl(), review.rating().value(),
            review.comment(), mine.driverName(), mine.driverPhotoUrl(),
            driver == null ? null : driver.rating().value(), driver == null ? null : driver.comment(),
            review.imageUrls(), review.createdAt());
    }
}
