package com.amansi.reviews.application;

import com.amansi.reviews.domain.VendorReviewView;
import org.jspecify.annotations.Nullable;

public record VendorReviewItem(VendorReviewView review, @Nullable String reviewerAvatarUrl) {
}
