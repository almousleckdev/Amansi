package com.amansi.reviews.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface VendorReviewRepository {

    Page<VendorReviewView> list(UUID businessId, VendorReviewFilter filter, PageRequest pageRequest);

    RatingSummary summary(UUID businessId);

    Optional<ReviewRef> findOwned(UUID businessId, UUID reviewId);

    void saveReply(UUID businessId, UUID reviewId, String body, UUID repliedBy, Instant now);
}
