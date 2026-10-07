package com.amansi.reviews.interfaces;

import com.amansi.reviews.application.VendorReviewList;
import com.amansi.sharedkernel.Page;

public record VendorReviewListResponse(ReviewsSummaryResponse summary, Page<VendorReviewResponse> reviews) {

    static VendorReviewListResponse from(VendorReviewList list) {
        return new VendorReviewListResponse(
            ReviewsSummaryResponse.from(list.summary()), list.reviews().map(VendorReviewResponse::from));
    }
}
