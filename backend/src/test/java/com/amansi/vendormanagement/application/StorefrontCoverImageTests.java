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

class StorefrontCoverImageTests {

    private static final Clock NOON = Clock.fixed(Instant.parse("2026-09-25T12:00:00Z"), ZoneOffset.UTC);
    private static final UUID LOCATION_ID = UUID.randomUUID();

    private static StorefrontLocationQueryService serviceWithCover(@Nullable String coverImageUrl) {
        var snapshot = new PublicLocationSnapshot(
            LOCATION_ID, UUID.randomUUID(), "Sky Buffet", "ACI 2000", "Bamako", "District", 12.6392, -8.0029,
            LocationStatus.OPEN, 0, OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0)), "Sky Buffet",
            "+22370000000", null, coverImageUrl,
            BusinessType.RESTAURANT, BusinessStatus.ACTIVE, null, null);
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
                return new Page<>(List.of(snapshot), 0, 20, 1);
            }

            @Override
            public java.util.List<PublicLocationSnapshot> findOfBusinesses(java.util.Collection<UUID> businessIds, @Nullable GeoPoint pin) {
                return java.util.List.of();
            }

            @Override
            public Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin) {
                return Optional.of(snapshot);
            }
        };
        return new StorefrontLocationQueryService(reader, NOON, DeliveryAreaPolicy.enforcing(), new NearbyPolicy(10_000), mock(SubscriptionService.class), mock(com.amansi.platformadmin.application.CategoryQueryService.class),
            new BookableLocations(BookingRules.everywhere(BookingSettings.usual()), mock(DiningTableRepository.class)));
    }

    @Test
    void theCoverImageOfTheBusinessReachesTheStorefrontView() {
        var view = serviceWithCover("https://cdn/cover.jpg").find(LOCATION_ID, null).orElseThrow();

        assertThat(view.businessCoverImageUrl()).isEqualTo("https://cdn/cover.jpg");
    }

    @Test
    void aBusinessWithoutACoverImageHasNone() {
        var page = serviceWithCover(null).list(null, PageRequest.of(0, 20, 50));

        assertThat(page.items()).singleElement().satisfies(location -> assertThat(location.businessCoverImageUrl()).isNull());
    }
}
