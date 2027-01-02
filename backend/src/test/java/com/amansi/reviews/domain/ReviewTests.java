package com.amansi.reviews.domain;

import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ReviewTests {

    private static final Instant NOW = Instant.parse("2026-10-01T10:00:00Z");

    private static Review review(int rating, String reviewerName, String comment) {
        return Review.write(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), reviewerName,
            new Rating(rating), comment, null, java.util.List.of(), NOW);
    }

    @ParameterizedTest
    @ValueSource(ints = {0, -1, 6, 100})
    void aRatingMustBeBetweenOneAndFive(int value) {
        assertThatThrownBy(() -> new Rating(value)).isInstanceOf(IllegalArgumentException.class);
    }

    @ParameterizedTest
    @ValueSource(ints = {1, 2, 3, 4, 5})
    void everyStarFromOneToFiveIsAValidRating(int value) {
        assertThat(new Rating(value).value()).isEqualTo(value);
    }

    @Test
    void fourAndFiveAreWarmAndOneAndTwoAreCritical() {
        assertThat(new Rating(5).isPositive()).isTrue();
        assertThat(new Rating(4).isPositive()).isTrue();
        assertThat(new Rating(3).isPositive()).isFalse();
        assertThat(new Rating(3).isNegative()).isFalse();
        assertThat(new Rating(2).isNegative()).isTrue();
        assertThat(new Rating(1).isNegative()).isTrue();
    }

    @Test
    void writingAReviewKeepsItsFields() {
        var orderId = UUID.randomUUID();
        var customerId = UUID.randomUUID();
        var review = Review.write(orderId, customerId, UUID.randomUUID(), UUID.randomUUID(), "Awa T.", new Rating(5), "Délicieux", null, java.util.List.of(), NOW);

        assertThat(review.subject().orderId()).isEqualTo(orderId);
        assertThat(review.customerId()).isEqualTo(customerId);
        assertThat(review.reviewerName()).isEqualTo("Awa T.");
        assertThat(review.rating().value()).isEqualTo(5);
        assertThat(review.comment()).isEqualTo("Délicieux");
        assertThat(review.createdAt()).isEqualTo(NOW);
        assertThat(review.id()).isNotNull();
    }

    @Test
    void theCommentIsTrimmedAndABlankCommentBecomesNone() {
        assertThat(review(4, "Awa T.", "  Très bon  ").comment()).isEqualTo("Très bon");
        assertThat(review(4, "Awa T.", "   ").comment()).isNull();
        assertThat(review(4, "Awa T.", null).comment()).isNull();
    }

    @Test
    void aCommentIsAtMostOneThousandCharacters() {
        assertThat(review(4, "Awa T.", "a".repeat(Review.MAX_COMMENT_LENGTH)).comment()).hasSize(Review.MAX_COMMENT_LENGTH);
        assertThatThrownBy(() -> review(4, "Awa T.", "a".repeat(Review.MAX_COMMENT_LENGTH + 1)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theReviewerNameIsRequiredAndBounded() {
        assertThatThrownBy(() -> review(4, "  ", "ok")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> review(4, "n".repeat(Review.MAX_REVIEWER_NAME_LENGTH + 1), "ok"))
            .isInstanceOf(IllegalArgumentException.class);
        assertThat(review(4, "  Awa T.  ", "ok").reviewerName()).isEqualTo("Awa T.");
    }

    @Test
    void aReviewWithoutDriverFeedbackRatesTheRestaurantOnly() {
        assertThat(review(5, "Awa T.", "ok").driverFeedback()).isNull();
    }

    @Test
    void aReviewCanAlsoRateTheDriverAsASeparateDimension() {
        var driver = UUID.randomUUID();
        var review = Review.write(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "Awa T.", new Rating(5),
            "Super repas", new DriverFeedback(driver, new Rating(2), "  Livreur en retard  "), java.util.List.of(), NOW);

        assertThat(review.rating().value()).isEqualTo(5);
        assertThat(review.comment()).isEqualTo("Super repas");
        assertThat(review.driverFeedback().driverId()).isEqualTo(driver);
        assertThat(review.driverFeedback().rating().value()).isEqualTo(2);
        assertThat(review.driverFeedback().comment()).isEqualTo("Livreur en retard");
    }

    @Test
    void driverFeedbackFollowsTheSameCommentRulesAsTheRestaurantReview() {
        assertThat(new DriverFeedback(UUID.randomUUID(), new Rating(4), "   ").comment()).isNull();
        assertThat(new DriverFeedback(UUID.randomUUID(), new Rating(4), null).comment()).isNull();
        assertThatThrownBy(() -> new DriverFeedback(UUID.randomUUID(), new Rating(4), "a".repeat(Review.MAX_COMMENT_LENGTH + 1)))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
