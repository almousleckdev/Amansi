package com.amansi.reviews.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.reviews.domain.DriverFeedback;
import com.amansi.reviews.domain.Rating;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewFilter;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.testsupport.PostgresIntegrationTest;
import com.amansi.testsupport.StorefrontSeed;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class ReviewQueryIntegrationTests extends PostgresIntegrationTest {

    private static final Instant NOW = Instant.parse("2026-09-25T12:00:00Z");
    private static final PageRequest FIRST_PAGE = PageRequest.of(0, 20, 50);

    @TestConfiguration
    static class FixedNoon {

        @Bean
        @Primary
        Clock fixedClock() {
            return Clock.fixed(NOW, ZoneOffset.UTC);
        }
    }

    @Autowired
    ReviewQueryService service;

    @Autowired
    ReviewRepository repository;

    StorefrontSeed seed;

    @BeforeEach
    void reset() {
        seed = new StorefrontSeed(postgres.getJdbcUrl());
        seed.reset();
    }

    private UUID openLocation(UUID business, String name) {
        var location = seed.location(business, name, 12.64, -8.0, "OPEN", 5000);
        seed.hoursEveryDay(location, business, "08:00", "22:00");
        return location;
    }

    private void review(UUID business, UUID location, int rating, String comment, Duration age) {
        repository.save(Review.write(
            UUID.randomUUID(), UUID.randomUUID(), business, location, "Awa T.", new Rating(rating), comment, null, java.util.List.of(),
            NOW.minus(age)));
    }

    @Test
    void theSummaryCountsEveryStarAndAveragesToOneDecimal() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        review(business, location, 5, "Top", Duration.ofDays(1));
        review(business, location, 5, "Super", Duration.ofDays(2));
        review(business, location, 4, "Bien", Duration.ofDays(3));

        var summary = service.summaryOf(location);

        assertThat(summary.count()).isEqualTo(3);
        assertThat(summary.average()).isEqualTo(4.7);
        assertThat(summary.distribution()).containsExactly(
            java.util.Map.entry(5, 2L), java.util.Map.entry(4, 1L), java.util.Map.entry(3, 0L),
            java.util.Map.entry(2, 0L), java.util.Map.entry(1, 0L));
    }

    @Test
    void thePhotosOfAReviewComeBackWithItOnTheLocationsReviews() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        var customer = UUID.randomUUID();
        var photo = "https://res.cloudinary.com/amansi/image/upload/v1/amansi/driver/" + customer + "/review_image_1.jpg";
        repository.save(Review.write(
            UUID.randomUUID(), customer, business, location, "Awa T.", new Rating(5), "Délicieux", null,
            java.util.List.of(photo), NOW.minus(Duration.ofDays(1))));
        review(business, location, 4, "Bien", Duration.ofDays(2));

        var items = service.reviewsOf(location, ReviewFilter.ALL, FIRST_PAGE).reviews().items();

        assertThat(items.get(0).imageUrls()).containsExactly(photo);
        assertThat(items.get(1).imageUrls()).isEmpty();
    }

    @Test
    void aLocationWithoutReviewsHasAnEmptySummary() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");

        assertThat(service.summaryOf(location).hasReviews()).isFalse();
        assertThat(service.reviewsOf(location, ReviewFilter.ALL, FIRST_PAGE).reviews().items()).isEmpty();
    }

    @Test
    void reviewsComeNewestFirstAndPageWithoutRepeating() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        review(business, location, 5, "oldest", Duration.ofDays(3));
        review(business, location, 4, "middle", Duration.ofDays(2));
        review(business, location, 3, "newest", Duration.ofDays(1));

        var first = service.reviewsOf(location, ReviewFilter.ALL, new PageRequest(0, 2)).reviews();
        var second = service.reviewsOf(location, ReviewFilter.ALL, new PageRequest(1, 2)).reviews();

        assertThat(first.items()).extracting("comment").containsExactly("newest", "middle");
        assertThat(second.items()).extracting("comment").containsExactly("oldest");
        assertThat(first.total()).isEqualTo(3);
    }

    @Test
    void theFiltersSelectRecentPositiveAndNegativeReviews() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        review(business, location, 5, "five-recent", Duration.ofDays(2));
        review(business, location, 4, "four-old", Duration.ofDays(60));
        review(business, location, 3, "three-recent", Duration.ofDays(5));
        review(business, location, 2, "two-recent", Duration.ofDays(1));
        review(business, location, 1, "one-old", Duration.ofDays(90));

        assertThat(commentsOf(location, ReviewFilter.ALL)).hasSize(5);
        assertThat(commentsOf(location, ReviewFilter.RECENT))
            .containsExactly("two-recent", "five-recent", "three-recent");
        assertThat(commentsOf(location, ReviewFilter.POSITIVE)).containsExactly("five-recent", "four-old");
        assertThat(commentsOf(location, ReviewFilter.NEGATIVE)).containsExactly("two-recent", "one-old");
    }

    @Test
    void filteringChangesTheListButNotTheOverallSummary() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        review(business, location, 5, "a", Duration.ofDays(1));
        review(business, location, 1, "b", Duration.ofDays(1));

        var negative = service.reviewsOf(location, ReviewFilter.NEGATIVE, FIRST_PAGE);

        assertThat(negative.reviews().items()).hasSize(1);
        assertThat(negative.summary().count()).isEqualTo(2);
        assertThat(negative.summary().average()).isEqualTo(3.0);
    }

    @Test
    void reviewsOfOneLocationNeverAppearUnderAnother() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var first = openLocation(business, "Awa ACI");
        var second = openLocation(business, "Awa Hamdallaye");
        review(business, first, 5, "only-first", Duration.ofDays(1));

        assertThat(service.summaryOf(second).count()).isZero();
        assertThat(commentsOf(second, ReviewFilter.ALL)).isEmpty();
        assertThat(service.summariesOf(List.of(first, second)).get(first).count()).isEqualTo(1);
        assertThat(service.summariesOf(List.of(first, second))).doesNotContainKey(second);
    }

    @Test
    void reviewsOfABusinessThatIsNotActiveAreHiddenAndItsLocationIsNotFound() {
        var suspended = seed.business("Chez Bakary", "SUSPENDED");
        var location = openLocation(suspended, "Bakary ACI");
        review(suspended, location, 5, "hidden", Duration.ofDays(1));

        assertThat(service.summaryOf(location).count()).isZero();
        assertThatThrownBy(() -> service.reviewsOf(location, ReviewFilter.ALL, FIRST_PAGE))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void anUnknownLocationIsNotFound() {
        assertThatThrownBy(() -> service.reviewsOf(UUID.randomUUID(), ReviewFilter.ALL, FIRST_PAGE))
            .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    void theRepositoryReportsWhetherALocationAlreadyHasReviews() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        assertThat(repository.existsForLocation(location)).isFalse();

        review(business, location, 5, "Top", Duration.ofDays(1));

        assertThat(repository.existsForLocation(location)).isTrue();
    }

    @Test
    void aDriverRatingNeverAppearsOnTheRestaurantReviewsOrAffectsItsSummary() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var location = openLocation(business, "Awa ACI");
        repository.save(Review.write(
            UUID.randomUUID(), UUID.randomUUID(), business, location, "Awa T.", new Rating(5), "Food was great",
            new DriverFeedback(UUID.randomUUID(), new Rating(1), "Driver was late"), java.util.List.of(), NOW.minus(Duration.ofDays(1))));

        var view = service.reviewsOf(location, ReviewFilter.ALL, FIRST_PAGE);

        assertThat(view.summary().average()).isEqualTo(5.0);
        assertThat(view.reviews().items()).singleElement().satisfies(item -> {
            assertThat(item.comment()).isEqualTo("Food was great");
            assertThat(item.rating()).isEqualTo(5);
        });
    }

    @Test
    void aDriverIsRatedAcrossDifferentRestaurantsAndOnlyForTheirOwnDeliveries() {
        var business = seed.business("Chez Awa", "ACTIVE");
        var first = openLocation(business, "Awa ACI");
        var second = openLocation(business, "Awa Hamdallaye");
        var driver = UUID.randomUUID();
        var otherDriver = UUID.randomUUID();
        driverReview(business, first, driver, 5);
        driverReview(business, second, driver, 4);
        driverReview(business, second, otherDriver, 1);
        review(business, first, 3, "no driver rated", Duration.ofDays(1));

        var summary = repository.driverSummaryOf(driver);

        assertThat(summary.count()).isEqualTo(2);
        assertThat(summary.average()).isEqualTo(4.5);
        assertThat(repository.driverSummaryOf(otherDriver).average()).isEqualTo(1.0);
        assertThat(repository.driverSummaryOf(UUID.randomUUID()).hasReviews()).isFalse();
    }

    private void driverReview(UUID business, UUID location, UUID driver, int driverRating) {
        repository.save(Review.write(
            UUID.randomUUID(), UUID.randomUUID(), business, location, "Awa T.", new Rating(5), "ok",
            new DriverFeedback(driver, new Rating(driverRating), null), java.util.List.of(), NOW.minus(Duration.ofDays(1))));
    }

    private List<String> commentsOf(UUID location, ReviewFilter filter) {
        return service.reviewsOf(location, filter, FIRST_PAGE).reviews().items().stream()
            .map(item -> item.comment()).toList();
    }
}
