package com.amansi.reviews.application;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.reviews.domain.PublicReview;
import com.amansi.reviews.domain.PublicReviewReader;
import com.amansi.reviews.domain.RatingSummary;
import com.amansi.reviews.domain.ReviewFilter;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;

@NamedInterface
@Service
public class ReviewQueryService {

    private final PublicReviewReader reader;
    private final StorefrontLocationQueryService locations;
    private final CustomerProfileService customers;
    private final Clock clock;

    public ReviewQueryService(
            PublicReviewReader reader, StorefrontLocationQueryService locations, CustomerProfileService customers,
            Clock clock) {
        this.reader = reader;
        this.locations = locations;
        this.customers = customers;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public RatingSummary summaryOf(UUID locationId) {
        return reader.summaryOf(locationId);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Map<UUID, RatingSummary> summariesOf(Collection<UUID> locationIds) {
        return reader.summariesOf(locationIds);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public LocationReviews reviewsOf(UUID locationId, ReviewFilter filter, PageRequest pageRequest) {
        locations.find(locationId, null)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        var page = reader.findPage(locationId, filter, clock.instant(), pageRequest);
        var avatars = customers.avatarUrlsOf(page.items().stream().map(PublicReview::customerId).toList());
        return new LocationReviews(
            reader.summaryOf(locationId),
            page.map(review -> review.withReviewerAvatarUrl(avatars.get(review.customerId()))));
    }

}
