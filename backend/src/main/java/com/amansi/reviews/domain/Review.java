package com.amansi.reviews.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public final class Review {

    public static final int MAX_COMMENT_LENGTH = ReviewComment.MAX_LENGTH;
    public static final int MAX_REVIEWER_NAME_LENGTH = 60;

    private final UUID id;
    private final ReviewSubject subject;
    private final UUID customerId;
    private final UUID businessId;
    private final UUID locationId;
    private final String reviewerName;
    private final Rating rating;
    private final @Nullable VisitMarks marks;
    private final @Nullable String comment;
    private final @Nullable DriverFeedback driverFeedback;
    private final List<String> imageUrls;
    private final Instant createdAt;

    private Review(
            UUID id, ReviewSubject subject, UUID customerId, UUID businessId, UUID locationId, String reviewerName,
            Rating rating, @Nullable VisitMarks marks, @Nullable String comment, @Nullable DriverFeedback driverFeedback, List<String> imageUrls,
            Instant createdAt) {
        this.id = id;
        this.subject = subject;
        this.customerId = customerId;
        this.businessId = businessId;
        this.locationId = locationId;
        this.reviewerName = reviewerName;
        this.rating = rating;
        this.marks = marks;
        this.comment = comment;
        this.driverFeedback = driverFeedback;
        this.imageUrls = List.copyOf(imageUrls);
        this.createdAt = createdAt;
    }

    public static Review write(
            UUID orderId, UUID customerId, UUID businessId, UUID locationId, String reviewerName, Rating rating,
            @Nullable String comment, @Nullable DriverFeedback driverFeedback, List<String> imageUrls, Instant now) {
        return new Review(
            UUID.randomUUID(), ReviewSubject.order(orderId), customerId, businessId, locationId,
            requireReviewerName(reviewerName), rating, null, ReviewComment.normalize(comment), driverFeedback,
            ReviewImages.ownedBy(customerId, imageUrls), now);
    }

    public static Review writeForVisit(
            RestaurantVisit visit, String reviewerName, Rating rating, @Nullable VisitMarks marks,
            @Nullable String comment, List<String> imageUrls, Instant now) {
        return new Review(
            UUID.randomUUID(), ReviewSubject.visit(visit.id()), visit.customerId(), visit.businessId(),
            visit.locationId(), requireReviewerName(reviewerName), rating, marks, ReviewComment.normalize(comment), null,
            ReviewImages.ownedBy(visit.customerId(), imageUrls), now);
    }

    public static Review reconstitute(
            UUID id, ReviewSubject subject, UUID customerId, UUID businessId, UUID locationId, String reviewerName,
            Rating rating, @Nullable VisitMarks marks, @Nullable String comment,
            @Nullable DriverFeedback driverFeedback, List<String> imageUrls, Instant createdAt) {
        return new Review(
            id, subject, customerId, businessId, locationId, reviewerName, rating, marks, comment, driverFeedback,
            imageUrls, createdAt);
    }

    private static String requireReviewerName(String reviewerName) {
        var trimmed = reviewerName.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_REVIEWER_NAME_LENGTH) {
            throw new IllegalArgumentException(
                "the reviewer name must be 1 to " + MAX_REVIEWER_NAME_LENGTH + " characters");
        }
        return trimmed;
    }

    public UUID id() {
        return id;
    }

    public ReviewSubject subject() {
        return subject;
    }

    public @Nullable VisitMarks marks() {
        return marks;
    }

    public UUID customerId() {
        return customerId;
    }

    public UUID businessId() {
        return businessId;
    }

    public UUID locationId() {
        return locationId;
    }

    public String reviewerName() {
        return reviewerName;
    }

    public Rating rating() {
        return rating;
    }

    public @Nullable String comment() {
        return comment;
    }

    public @Nullable DriverFeedback driverFeedback() {
        return driverFeedback;
    }

    public List<String> imageUrls() {
        return imageUrls;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
