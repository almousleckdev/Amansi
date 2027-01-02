package com.amansi.reviews.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.RestaurantVisitRepository;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.VisitMarks;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class VisitReviewService {

    private final RestaurantVisitRepository visits;
    private final ReviewDesk desk;
    private final Clock clock;

    public VisitReviewService(RestaurantVisitRepository visits, ReviewDesk desk, Clock clock) {
        this.visits = visits;
        this.desk = desk;
        this.clock = clock;
    }

    @Transactional
    public Review write(
            UUID customerId, UUID visitId, int rating, @Nullable VisitMarks marks, @Nullable String comment,
            @Nullable List<String> imageUrls) {
        var visit = visits.find(visitId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("visit not found"));
        var now = clock.instant();
        if (!visit.isReviewableAt(now)) {
            throw new ConflictException("this visit can not be reviewed", "VISIT_NOT_REVIEWABLE", Map.of());
        }
        return desk.publish(Review.writeForVisit(
            visit, desk.reviewerNameOf(customerId), new Rating(rating), marks, comment,
            imageUrls == null ? List.of() : imageUrls, now));
    }
}
