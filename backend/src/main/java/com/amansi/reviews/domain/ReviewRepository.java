package com.amansi.reviews.domain;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface ReviewRepository {

    void save(Review review);

    boolean existsForLocation(UUID locationId);

    Optional<Review> findByOrderAndCustomer(UUID orderId, UUID customerId);

    List<Review> findByCustomer(UUID customerId);

    RatingSummary driverSummaryOf(UUID driverId);
}
