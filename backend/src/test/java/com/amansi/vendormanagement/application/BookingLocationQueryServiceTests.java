package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.LocationStatus;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.time.LocalTime;
import java.util.Set;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class BookingLocationQueryServiceTests {

    private static final UUID LOCATION_ID = UUID.randomUUID();
    private static final UUID BUSINESS_ID = UUID.randomUUID();

    private static BookingLocationQueryService serviceFor(int capacity, @Nullable OpeningHours hours) {
        var snapshot = new PublicLocationSnapshot(
            LOCATION_ID, BUSINESS_ID, "ACI 2000", "Rue 1", "Bamako", "District", 12.6392, -8.0029,
            LocationStatus.CLOSED, 3000, capacity, hours, "Chez Fatou", "+22370000000", null, null, BusinessType.RESTAURANT, BusinessStatus.ACTIVE, null);
        PublicLocationReader reader = new PublicLocationReader() {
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
                return locationId.equals(LOCATION_ID) ? Optional.of(snapshot) : Optional.empty();
            }
        };
        return new BookingLocationQueryService(reader, org.mockito.Mockito.mock(com.amansi.vendormanagement.domain.LocationRepository.class));
    }

    private static final OpeningHours EIGHT_TO_TEN = OpeningHours.everyDay(LocalTime.of(8, 0), LocalTime.of(22, 0));

    @Test
    void anUnknownLocationIsNotBookable() {
        assertThat(serviceFor(40, EIGHT_TO_TEN).find(UUID.randomUUID())).isEmpty();
    }

    @Test
    void carriesTheBusinessTheNameAndTheCapacity() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.businessId()).isEqualTo(BUSINESS_ID);
        assertThat(location.name()).isEqualTo("ACI 2000");
        assertThat(location.businessDisplayName()).isEqualTo("Chez Fatou");
        assertThat(location.capacityPerSlot()).isEqualTo(40);
        assertThat(location.takesBookings()).isTrue();
    }

    @Test
    void aLocationWithoutCapacityDoesNotTakeBookings() {
        assertThat(serviceFor(0, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow().takesBookings()).isFalse();
    }

    @Test
    void isOpenOnlyInsideTheOpeningHoursOfTheOperatingZone() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.isOpenAt(Instant.parse("2026-10-10T19:00:00Z"))).isTrue();
        assertThat(location.isOpenAt(Instant.parse("2026-10-10T23:00:00Z"))).isFalse();
        assertThat(location.isOpenAt(Instant.parse("2026-10-10T06:00:00Z"))).isFalse();
    }

    @Test
    void theManualClosedToggleDoesNotStopFutureBookings() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.isOpenAt(Instant.parse("2026-10-20T19:00:00Z"))).isTrue();
    }

    @Test
    void aLocationWithoutOpeningHoursIsNeverOpen() {
        var location = serviceFor(40, null).find(LOCATION_ID).orElseThrow();

        assertThat(location.isOpenAt(Instant.parse("2026-10-10T19:00:00Z"))).isFalse();
    }
}
