package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.LocationReviews;
import com.amansi.sharedkernel.Page;


public record ReviewsResponse(ReviewsSummaryResponse summary, Page<ReviewsItemResponse> reviews) {

    public static ReviewsResponse from(LocationReviews reviews) {
        return new ReviewsResponse(ReviewsSummaryResponse.from(reviews.summary()), reviews.reviews().map(ReviewsItemResponse::from));
    }
}
