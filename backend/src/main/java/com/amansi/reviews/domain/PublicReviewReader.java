package com.amansi.reviews.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface PublicReviewReader {

    RatingSummary summaryOf(UUID locationId);

    Map<UUID, RatingSummary> summariesOf(Collection<UUID> locationIds);

    Page<PublicReview> findPage(UUID locationId, ReviewFilter filter, Instant now, PageRequest pageRequest);
}
