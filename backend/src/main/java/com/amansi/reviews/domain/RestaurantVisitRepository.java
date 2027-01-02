package com.amansi.reviews.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface RestaurantVisitRepository {

    void lockStaysOf(UUID customerId, UUID locationId);

    Optional<RestaurantVisit> find(UUID visitId, UUID customerId);

    Optional<RestaurantVisit> findByTableVisit(UUID tableVisitId, UUID customerId);

    Optional<RestaurantVisit> findByBooking(UUID bookingId);

    Optional<RestaurantVisit> findBookedStayDuring(UUID customerId, UUID locationId, Instant from, Instant until);

    Optional<RestaurantVisit> findTableStayDuring(UUID customerId, UUID locationId, Instant from, Instant until);

    void save(RestaurantVisit visit);

    void deleteUnreviewed(UUID visitId);

    List<RestaurantVisit> toReview(UUID customerId, Instant now);

    List<RestaurantVisit> claimRequests(Instant endedBefore, Instant now);

    List<RestaurantVisit> claimReminders(Instant askedBefore, Instant now);
}
