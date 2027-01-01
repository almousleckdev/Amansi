package com.amansi.vendormanagement.application;

import com.amansi.testsupport.BookingRules;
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
import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.LocationRepository;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Set;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.mock;

class BookingLocationQueryServiceTests {

    private static final UUID LOCATION_ID = UUID.randomUUID();
    private static final UUID BUSINESS_ID = UUID.randomUUID();

    private static BookingLocationQueryService serviceFor(int capacity, @Nullable OpeningHours hours) {
        return serviceFor(capacity, hours, BookingSettings.usual());
    }

    private static BookingLocationQueryService serviceFor(
            int capacity, @Nullable OpeningHours hours, BookingSettings settings) {
        var snapshot = new PublicLocationSnapshot(
            LOCATION_ID, BUSINESS_ID, "ACI 2000", "Rue 1", "Bamako", "District", 12.6392, -8.0029,
            LocationStatus.CLOSED, capacity, hours, "Chez Fatou", "+22370000000", null, null, BusinessType.RESTAURANT, BusinessStatus.ACTIVE, null, null);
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
                return locationId.equals(LOCATION_ID) ? Optional.of(snapshot) : Optional.empty();
            }
        };
        var tables = mock(DiningTableRepository.class);
        return new BookingLocationQueryService(
            reader, mock(LocationRepository.class), new BookableLocations(BookingRules.everywhere(settings), tables), tables);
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
        assertThat(location.seating().seatCount()).isEqualTo(40);
        assertThat(location.takesBookings()).isTrue();
    }

    @Test
    void aLocationWithoutCapacityDoesNotTakeBookings() {
        assertThat(serviceFor(0, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow().takesBookings()).isFalse();
    }

    @Test
    void isOpenOnlyInsideTheOpeningHoursOfTheOperatingZone() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T19:00:00Z"))).isTrue();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T23:00:00Z"))).isFalse();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T06:00:00Z"))).isFalse();
    }

    @Test
    void theManualClosedToggleDoesNotStopFutureBookings() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-20T19:00:00Z"))).isTrue();
    }

    @Test
    void aLocationWithoutOpeningHoursIsNeverOpen() {
        var location = serviceFor(40, null).find(LOCATION_ID).orElseThrow();

        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T19:00:00Z"))).isFalse();
    }

    @Test
    void theLastArrivalIsOneHourBeforeClosing() {
        var location = serviceFor(40, EIGHT_TO_TEN).find(LOCATION_ID).orElseThrow();

        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T21:00:00Z"))).isTrue();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T21:30:00Z"))).isFalse();
    }

    @Test
    void aClosedDayWelcomesNobodyEvenAfterMidnight() {
        var evenings = OpeningHours.everyDay(LocalTime.of(18, 0), LocalTime.of(3, 0));
        var closedOnTheTenth = new BookingSettings(
            true, Duration.ofHours(2), Duration.ofHours(2), 20, Set.of(LocalDate.of(2026, 10, 10)));
        var location = serviceFor(40, evenings, closedOnTheTenth).find(LOCATION_ID).orElseThrow();

        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T01:00:00Z"))).isTrue();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-10T19:00:00Z"))).isFalse();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-11T01:00:00Z"))).isFalse();
        assertThat(location.welcomesArrivalAt(Instant.parse("2026-10-11T19:00:00Z"))).isTrue();
    }
}
