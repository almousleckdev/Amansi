package com.amansi.reviews.application;

import com.amansi.reviews.domain.PublicReview;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.sharedkernel.Page;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record LocationReviews(RatingSummary summary, Page<PublicReview> reviews) {
}
