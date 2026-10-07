package com.amansi.reviews.application;

import com.amansi.cartordering.application.ReviewableOrderQuery;
import com.amansi.customeridentity.application.CustomerProfileService;
import com.amansi.deliverydispatch.application.DeliveryDriverQuery;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.DriverFeedback;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;


import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class ReviewService {

    private static final String ANONYMOUS_REVIEWER = "Client";

    private final ReviewableOrderQuery orders;
    private final DeliveryDriverQuery deliveries;
    private final CustomerProfileService customers;
    private final ReviewRepository reviews;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    public ReviewService(
            ReviewableOrderQuery orders, DeliveryDriverQuery deliveries, CustomerProfileService customers,
            ReviewRepository reviews, ApplicationEventPublisher events, Clock clock) {
        this.events = events;
        this.orders = orders;
        this.deliveries = deliveries;
        this.customers = customers;
        this.reviews = reviews;
        this.clock = clock;
    }

    @Transactional
    public Review write(
            UUID customerId, UUID orderId, int rating, @Nullable String comment, @Nullable Integer driverRating,
            @Nullable String driverComment, @Nullable List<String> imageUrls) {
        var order = orders.deliveredOrderOf(customerId, orderId)
            .orElseThrow(() -> new ConflictException(
                "only a delivered order can be reviewed", "ORDER_NOT_REVIEWABLE", Map.of()));
        if (reviews.findByOrderAndCustomer(orderId, customerId).isPresent()) {
            throw alreadyReviewed();
        }
        var review = Review.write(
            orderId, customerId, order.businessId(), order.locationId(), reviewerNameOf(customerId),
            new Rating(rating), comment, driverFeedbackFor(orderId, driverRating, driverComment),
            imageUrls == null ? List.of() : imageUrls, clock.instant());
        try {
            reviews.save(review);
        } catch (DuplicateKeyException duplicate) {
            throw alreadyReviewed();
        }
        events.publishEvent(new ReviewReceived(review.businessId(), rating));
        return review;
    }

    public List<Review> reviewsOf(UUID customerId) {
        return reviews.findByCustomer(customerId);
    }

    public Review reviewOf(UUID customerId, UUID orderId) {
        return reviews.findByOrderAndCustomer(orderId, customerId)
            .orElseThrow(() -> new ResourceNotFoundException("review not found"));
    }

    private @Nullable DriverFeedback driverFeedbackFor(
            UUID orderId, @Nullable Integer driverRating, @Nullable String driverComment) {
        if (driverRating == null) {
            return null;
        }
        var driverId = deliveries.driverOfDeliveredOrder(orderId)
            .orElseThrow(() -> new ConflictException(
                "this order had no driver to rate", "ORDER_NOT_REVIEWABLE", Map.of()));
        return new DriverFeedback(driverId, new Rating(driverRating), driverComment);
    }

    private String reviewerNameOf(UUID customerId) {
        var name = customers.getProfile(customerId).name();
        return name == null || name.isBlank() ? ANONYMOUS_REVIEWER : name.trim();
    }

    private static ConflictException alreadyReviewed() {
        return new ConflictException("this order has already been reviewed", "ALREADY_REVIEWED", Map.of());
    }
}
