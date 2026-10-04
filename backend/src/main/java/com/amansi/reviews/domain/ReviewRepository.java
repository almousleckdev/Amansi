package com.amansi.reviews.domain;

import java.util.UUID;

public interface ReviewRepository {

    void save(Review review);

    boolean existsForLocation(UUID locationId);

    RatingSummary driverSummaryOf(UUID driverId);
}
