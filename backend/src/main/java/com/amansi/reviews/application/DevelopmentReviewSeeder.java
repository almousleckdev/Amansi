package com.amansi.reviews.application;

import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService.PublicLocation;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.UUID;

@Service
public class DevelopmentReviewSeeder {

    private static final int PAGE_SIZE = 50;

    private static final List<SampleReview> SAMPLES = List.of(
        new SampleReview("Awa T.", 5, "Très bon repas, la livraison était rapide et le livreur très poli.", Duration.ofDays(2)),
        new SampleReview("Moussa K.", 4, "Portions généreuses et bon rapport qualité-prix. Je recommande.", Duration.ofDays(9)));

    private final StorefrontLocationQueryService locations;
    private final ReviewRepository reviews;
    private final Clock clock;

    public DevelopmentReviewSeeder(StorefrontLocationQueryService locations, ReviewRepository reviews, Clock clock) {
        this.locations = locations;
        this.reviews = reviews;
        this.clock = clock;
    }

    public int seedMissing() {
        var seeded = 0;
        var page = 0;
        com.amansi.sharedkernel.Page<PublicLocation> current;
        do {
            current = locations.list(null, new PageRequest(page++, PAGE_SIZE));
            for (var location : current.items()) {
                if (!reviews.existsForLocation(location.id())) {
                    seed(location);
                    seeded++;
                }
            }
        } while ((long) page * PAGE_SIZE < current.total());
        return seeded;
    }

    private void seed(PublicLocation location) {
        var now = clock.instant();
        for (var sample : SAMPLES) {
            reviews.save(Review.write(
                UUID.randomUUID(), UUID.randomUUID(), location.businessId(), location.id(), sample.reviewerName(),
                new Rating(sample.rating()), sample.comment(), null, now.minus(sample.age())));
        }
    }

    private record SampleReview(String reviewerName, int rating, String comment, Duration age) {
    }
}
