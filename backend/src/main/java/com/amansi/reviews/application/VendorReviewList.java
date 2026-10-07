package com.amansi.reviews.application;

import com.amansi.reviews.domain.RatingSummary;
import com.amansi.sharedkernel.Page;

public record VendorReviewList(Page<VendorReviewItem> reviews, RatingSummary summary) {
}
