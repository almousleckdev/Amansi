package com.amansi.reviews.application;

import com.amansi.vendormanagement.application.BookableLocations;
import com.amansi.testsupport.BookingRules;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.application.SubscriptionService;
import com.amansi.reviews.domain.Review;
import com.amansi.reviews.domain.ReviewRepository;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.NearbyPolicy;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.ArrayList;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

import static org.mockito.Mockito.mock;
import static org.assertj.core.api.Assertions.assertThat;

class DevelopmentReviewSeederTests {

    private static final Instant NOW = Instant.parse("2026-10-04T10:00:00Z");

    private static final class InMemoryReviews implements ReviewRepository {
        final List<Review> saved = new ArrayList<>();
        final Set<UUID> withReviews = new HashSet<>();

        @Override
        public void save(Review review) {
            saved.add(review);
            withReviews.add(review.locationId());
        }

        @Override
        public boolean existsForLocation(UUID locationId) {
            return withReviews.contains(locationId);
        }

        @Override
        public java.util.List<Review> findByCustomer(UUID customerId) {
            return java.util.List.of();
        }

        @Override
        public java.util.Optional<Review> findByOrderAndCustomer(UUID orderId, UUID customerId) {
            return java.util.Optional.empty();
        }

        @Override
        public com.amansi.reviews.domain.RatingSummary driverSummaryOf(UUID driverId) {
            return com.amansi.reviews.domain.RatingSummary.empty();
        }
    }

    private static PublicLocationSnapshot snapshot(UUID id) {
        return new PublicLocationSnapshot(
            id, UUID.randomUUID(), "Branch " + id, "Rue 1", "Bamako", "District", 12.6392, -8.0029,
            LocationStatus.OPEN, 0, null, "Restaurant", "+22370000000", null, null, BusinessType.RESTAURANT, BusinessStatus.ACTIVE, null, null);
    }

    private static StorefrontLocationQueryService locationsOf(List<UUID> ids) {
        var snapshots = ids.stream().map(DevelopmentReviewSeederTests::snapshot).toList();
        PublicLocationReader reader = new PublicLocationReader() {
            @Override
            public java.util.List<PublicLocationSnapshot> findApprovedAfter(GeoPoint pin, int radiusMeters, java.time.Instant approvedAfter, int limit) {
                return java.util.List.of();
            }

            @Override
            public java.util.Map<UUID, java.util.List<UUID>> categoryIdsOf(java.util.Collection<UUID> businessIds) {
                return java.util.Map.of();
            }

            @Override
            public Page<PublicLocationSnapshot> findPage(@Nullable GeoPoint pin, int radiusMeters, PageRequest pageRequest, @Nullable Set<UUID> categoryIds) {
                var from = (int) Math.min(pageRequest.offset(), snapshots.size());
                var to = Math.min(from + pageRequest.size(), snapshots.size());
                return new Page<>(snapshots.subList(from, to), pageRequest.page(), pageRequest.size(), snapshots.size());
            }

            @Override
            public java.util.List<PublicLocationSnapshot> findOfBusinesses(java.util.Collection<UUID> businessIds, @Nullable GeoPoint pin) {
                return java.util.List.of();
            }

            @Override
            public Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin) {
                return snapshots.stream().filter(snapshot -> snapshot.id().equals(locationId)).findFirst();
            }
        };
        return new StorefrontLocationQueryService(
            reader, Clock.fixed(NOW, ZoneOffset.UTC), DeliveryAreaPolicy.enforcing(), new NearbyPolicy(10_000), mock(SubscriptionService.class), mock(com.amansi.platformadmin.application.CategoryQueryService.class),
            new BookableLocations(BookingRules.everywhere(BookingSettings.usual()), mock(DiningTableRepository.class)));
    }

    private static DevelopmentReviewSeeder seeder(List<UUID> locations, InMemoryReviews reviews) {
        return new DevelopmentReviewSeeder(locationsOf(locations), reviews, Clock.fixed(NOW, ZoneOffset.UTC));
    }

    @Test
    void everyLocationWithoutReviewsGetsExactlyTwo() {
        var first = UUID.randomUUID();
        var second = UUID.randomUUID();
        var reviews = new InMemoryReviews();

        var seeded = seeder(List.of(first, second), reviews).seedMissing();

        assertThat(seeded).isEqualTo(2);
        assertThat(reviews.saved).hasSize(4);
        assertThat(reviews.saved.stream().filter(review -> review.locationId().equals(first))).hasSize(2);
        assertThat(reviews.saved.stream().filter(review -> review.locationId().equals(second))).hasSize(2);
    }

    @Test
    void aLocationThatAlreadyHasReviewsIsLeftAlone() {
        var reviewed = UUID.randomUUID();
        var bare = UUID.randomUUID();
        var reviews = new InMemoryReviews();
        reviews.withReviews.add(reviewed);

        var seeded = seeder(List.of(reviewed, bare), reviews).seedMissing();

        assertThat(seeded).isEqualTo(1);
        assertThat(reviews.saved).allMatch(review -> review.locationId().equals(bare));
    }

    @Test
    void runningTwiceDoesNotAddMore() {
        var location = UUID.randomUUID();
        var reviews = new InMemoryReviews();
        var seeder = seeder(List.of(location), reviews);

        seeder.seedMissing();
        var secondRun = seeder.seedMissing();

        assertThat(secondRun).isZero();
        assertThat(reviews.saved).hasSize(2);
    }

    @Test
    void seededReviewsAreValidDistinctAndInThePast() {
        var location = UUID.randomUUID();
        var reviews = new InMemoryReviews();

        seeder(List.of(location), reviews).seedMissing();

        assertThat(reviews.saved).extracting(review -> review.subject().orderId()).doesNotHaveDuplicates();
        assertThat(reviews.saved).allSatisfy(review -> {
            assertThat(review.rating().value()).isBetween(1, 5);
            assertThat(review.comment()).isNotBlank();
            assertThat(review.createdAt()).isBefore(NOW);
        });
    }

    @Test
    void seedsEveryLocationAcrossSeveralPages() {
        var ids = java.util.stream.IntStream.range(0, 120).mapToObj(i -> UUID.randomUUID()).toList();
        var reviews = new InMemoryReviews();

        var seeded = seeder(ids, reviews).seedMissing();

        assertThat(seeded).isEqualTo(120);
        assertThat(reviews.saved).hasSize(240);
    }

    @Test
    void thereIsNothingToSeedWithoutLocations() {
        assertThat(seeder(List.of(), new InMemoryReviews()).seedMissing()).isZero();
    }
}
