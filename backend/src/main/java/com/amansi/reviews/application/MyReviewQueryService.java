package com.amansi.reviews.application;

import com.amansi.driveridentity.application.DriverCard;
import com.amansi.driveridentity.application.DriverCardQueryService;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Service
public class MyReviewQueryService {

    private final ReviewRepository reviews;
    private final StorefrontLocationQueryService locations;
    private final DriverCardQueryService drivers;

    public MyReviewQueryService(
            ReviewRepository reviews, StorefrontLocationQueryService locations, DriverCardQueryService drivers) {
        this.reviews = reviews;
        this.locations = locations;
        this.drivers = drivers;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public List<MyReview> reviewsOf(UUID customerId) {
        return reviews.findByCustomer(customerId).stream().map(this::describe).toList();
    }

    private MyReview describe(Review review) {
        var location = locations.find(review.locationId(), null);
        var driver = review.driverFeedback() == null
            ? Optional.<DriverCard>empty()
            : drivers.find(review.driverFeedback().driverId());
        return new MyReview(
            review,
            location.map(found -> found.businessDisplayName()).orElse(""),
            location.map(found -> found.businessLogoUrl()).orElse(null),
            driver.map(DriverCard::fullName).orElse(null),
            driver.map(DriverCard::profilePhotoUrl).orElse(null));
    }
}
