package com.amansi.reviews.application;

import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.reviews.domain.RestaurantVisitRepository;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class VisitToReviewQueryService {

    private final RestaurantVisitRepository visits;
    private final StorefrontLocationQueryService locations;
    private final Clock clock;

    public VisitToReviewQueryService(
            RestaurantVisitRepository visits, StorefrontLocationQueryService locations, Clock clock) {
        this.visits = visits;
        this.locations = locations;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public List<VisitToReview> toReview(UUID customerId) {
        return visits.toReview(customerId, clock.instant()).stream()
            .map(visit -> new VisitToReview(visit, locations.find(visit.locationId(), null)
                .map(found -> found.businessLogoUrl()).orElse(null)))
            .toList();
    }
}
