package com.amansi.vendormanagement.application;

import com.amansi.testsupport.BookingRules;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.NearbyPolicy;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneOffset;
import java.util.Set;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.mockito.Mockito.mock;
import static org.assertj.core.api.Assertions.assertThat;

class StorefrontDeliveryAreaPolicyTests {

    private static final Clock NOON = Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
    private static final GeoPoint PIN = GeoPoint.of(0.4162, 9.4673);
    private static final UUID LOCATION_ID = UUID.randomUUID();

    private static PublicLocationSnapshot snapshotAt(@Nullable Double distanceMeters) {
        return new PublicLocationSnapshot(
            LOCATION_ID, UUID.randomUUID(), "Sky Buffet", "ACI 2000", "Bamako", "District", 12.6392, -8.0029,
            LocationStatus.OPEN, 0, OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0)), "Sky Buffet",
            "+22370000000", null, null,
            BusinessType.RESTAURANT, BusinessStatus.ACTIVE, distanceMeters, null);
    }

    private static StorefrontLocationQueryService serviceWith(DeliveryAreaPolicy policy, @Nullable Double distance) {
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
                return new Page<>(List.of(snapshotAt(distance)), 0, 20, 1);
            }

            @Override
            public java.util.List<PublicLocationSnapshot> findOfBusinesses(java.util.Collection<UUID> businessIds, @Nullable GeoPoint pin) {
                return java.util.List.of();
            }

            @Override
            public Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin) {
                return Optional.of(snapshotAt(distance));
            }
        };
        return new StorefrontLocationQueryService(reader, NOON, policy, new NearbyPolicy(10_000), mock(SubscriptionService.class), mock(com.amansi.platformadmin.application.CategoryQueryService.class),
            new BookableLocations(BookingRules.everywhere(BookingSettings.usual()), mock(DiningTableRepository.class)));
    }

    @Test
    void aLocationInsideThePlatformRadiusCanTakeOrders() {
        var view = serviceWith(DeliveryAreaPolicy.enforcing(), 4_200.0).find(LOCATION_ID, PIN).orElseThrow();

        assertThat(view.canOrder()).isTrue();
        assertThat(view.cannotOrderReason()).isNull();
        assertThat(view.deliverable()).isTrue();
    }

    @Test
    void thePlatformRadiusIncludesItsOwnEdgeAndNothingBeyondIt() {
        var edge = serviceWith(DeliveryAreaPolicy.enforcing(), 10_000.0).find(LOCATION_ID, PIN).orElseThrow();
        var beyond = serviceWith(DeliveryAreaPolicy.enforcing(), 10_000.1).find(LOCATION_ID, PIN).orElseThrow();

        assertThat(edge.canOrder()).isTrue();
        assertThat(beyond.canOrder()).isFalse();
        assertThat(beyond.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
    }

    @Test
    void enforcingBlocksALocationBeyondThePlatformRadius() {
        var view = serviceWith(DeliveryAreaPolicy.enforcing(), 1_000_000.0).find(LOCATION_ID, PIN).orElseThrow();

        assertThat(view.canOrder()).isFalse();
        assertThat(view.cannotOrderReason()).isEqualTo("OUTSIDE_DELIVERY_AREA");
        assertThat(view.deliverable()).isFalse();
    }

    @Test
    void ignoringLetsAnOpenLocationTakeOrdersFromAnywhereAndKeepsTheRealDistance() {
        var view = serviceWith(DeliveryAreaPolicy.ignoring(), 1_000_000.0).find(LOCATION_ID, PIN).orElseThrow();

        assertThat(view.canOrder()).isTrue();
        assertThat(view.cannotOrderReason()).isNull();
        assertThat(view.deliverable()).isTrue();
        assertThat(view.distanceMeters()).isEqualTo(1_000_000.0);
    }

    @Test
    void ignoringStillAppliesToTheListAndStillRespectsOtherReasons() {
        var page = serviceWith(DeliveryAreaPolicy.ignoring(), 1_000_000.0).list(PIN, PageRequest.of(0, 20, 50));

        assertThat(page.items()).singleElement().satisfies(location -> assertThat(location.canOrder()).isTrue());
    }

    @Test
    void ignoringWithoutAPinStaysUndetermined() {
        var view = serviceWith(DeliveryAreaPolicy.ignoring(), null).find(LOCATION_ID, null).orElseThrow();

        assertThat(view.deliverable()).isNull();
        assertThat(view.canOrder()).isTrue();
    }
}
