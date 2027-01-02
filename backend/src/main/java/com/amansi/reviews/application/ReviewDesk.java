package com.amansi.reviews.application;

import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.platform.api.ConflictException;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;

import java.util.Map;
import java.util.UUID;

@Service
public class ReviewDesk {

    private static final String ANONYMOUS_REVIEWER = "Client";

    private final CustomerProfileService customers;
    private final ReviewRepository reviews;
    private final ApplicationEventPublisher events;

    public ReviewDesk(CustomerProfileService customers, ReviewRepository reviews, ApplicationEventPublisher events) {
        this.customers = customers;
        this.reviews = reviews;
        this.events = events;
    }

    String reviewerNameOf(UUID customerId) {
        var name = customers.getProfile(customerId).name();
        return name == null || name.isBlank() ? ANONYMOUS_REVIEWER : name.trim();
    }

    Review publish(Review review) {
        try {
            reviews.save(review);
        } catch (DuplicateKeyException duplicate) {
            throw alreadyReviewed();
        }
        events.publishEvent(new ReviewReceived(review.businessId(), review.rating().value()));
        return review;
    }

    static ConflictException alreadyReviewed() {
        return new ConflictException("this has already been reviewed", "ALREADY_REVIEWED", Map.of());
    }
}
