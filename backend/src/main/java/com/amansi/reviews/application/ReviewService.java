package com.amansi.reviews.application;

import com.amansi.cartordering.application.ReviewableOrderQuery;
import com.amansi.deliverydispatch.application.DeliveryDriverQuery;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.DriverFeedback;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
public class ReviewService {

    private final ReviewableOrderQuery orders;
    private final DeliveryDriverQuery deliveries;
    private final ReviewRepository reviews;
    private final ReviewDesk desk;
    private final Clock clock;

    public ReviewService(
            ReviewableOrderQuery orders, DeliveryDriverQuery deliveries, ReviewRepository reviews, ReviewDesk desk, Clock clock) {
        this.orders = orders;
        this.deliveries = deliveries;
        this.desk = desk;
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
            throw ReviewDesk.alreadyReviewed();
        }
        return desk.publish(Review.write(
            orderId, customerId, order.businessId(), order.locationId(), desk.reviewerNameOf(customerId),
            new Rating(rating), comment, driverFeedbackFor(orderId, driverRating, driverComment),
            imageUrls == null ? List.of() : imageUrls, clock.instant()));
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
}
