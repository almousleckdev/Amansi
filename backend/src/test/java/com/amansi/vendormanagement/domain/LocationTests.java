package com.amansi.vendormanagement.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LocationTests {

    private static final Instant NOW = Instant.parse("2024-01-01T00:00:00Z");
    private static final GeoPoint BAMAKO = GeoPoint.of(12.6392, -8.0029);

    private Location newLocation() {
        return Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);
    }

    @Test
    void creatingALocationStartsClosed() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);

        assertThat(location.status()).isEqualTo(LocationStatus.CLOSED);
    }

    @Test
    void openingWhileTheBusinessIsActiveSucceeds() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);

        location.open(NOW, true);

        assertThat(location.status()).isEqualTo(LocationStatus.OPEN);
    }

    @Test
    void openingWhileTheBusinessIsNotActiveThrows() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);

        assertThatThrownBy(() -> location.open(NOW, false)).isInstanceOf(DomainException.class);
        assertThat(location.status()).isEqualTo(LocationStatus.CLOSED);
    }

    @Test
    void canAcceptOrdersRequiresBothOpenStatusAndAnActiveBusiness() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);
        location.open(NOW, true);

        assertThat(location.canAcceptOrders(true)).isTrue();
        assertThat(location.canAcceptOrders(false)).isFalse();
    }

    @Test
    void aClosedLocationNeverAcceptsOrdersEvenIfTheBusinessIsActive() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);

        assertThat(location.canAcceptOrders(true)).isFalse();
    }

    @Test
    void closingNeedsNoBusinessCheck() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);
        location.open(NOW, true);

        location.close(NOW);

        assertThat(location.status()).isEqualTo(LocationStatus.CLOSED);
    }

    @Test
    void markingAnOpenLocationTemporarilyUnavailableSucceeds() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);
        location.open(NOW, true);

        location.markTemporarilyUnavailable(NOW);

        assertThat(location.status()).isEqualTo(LocationStatus.TEMPORARILY_UNAVAILABLE);
    }

    @Test
    void markingAClosedLocationTemporarilyUnavailableThrows() {
        var location = Location.create(TenantId.generate(), "Downtown Grill", "Rue 1", "Bamako", "Bamako", BAMAKO, 5000, OpeningHours.everyDay(java.time.LocalTime.of(8, 0), java.time.LocalTime.of(22, 0)), NOW);

        assertThatThrownBy(() -> location.markTemporarilyUnavailable(NOW)).isInstanceOf(IllegalStateException.class);
    }

    @Test
    void updatingDetailsAndOpeningHoursReplacesThem() {
        var location = newLocation();

        location.updateDetails("Uptown", "Rue 9", "Sikasso", "Sikasso", GeoPoint.of(11.3176, -5.6664), 2500);
        location.changeOpeningHours(new OpeningHours(java.util.List.of(
            new DaySchedule(java.time.DayOfWeek.FRIDAY, java.time.LocalTime.of(18, 0), java.time.LocalTime.of(2, 0)))));

        assertThat(location.name()).isEqualTo("Uptown");
        assertThat(location.city()).isEqualTo("Sikasso");
        assertThat(location.deliveryRadiusMeters()).isEqualTo(2500);
        assertThat(location.openingHours().days()).hasSize(1);
        assertThat(location.openingHours().days().get(0).closesNextDay()).isTrue();
    }

    @Test
    void updatingDetailsWithABlankNameOrNonPositiveRadiusIsRefused() {
        var location = newLocation();

        assertThatThrownBy(() -> location.updateDetails(" ", "Rue 9", "Sikasso", "Sikasso", GeoPoint.of(11.3, -5.6), 2500))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> location.updateDetails("Uptown", "Rue 9", "Sikasso", "Sikasso", GeoPoint.of(11.3, -5.6), 0))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void aNewLocationDoesNotTakeBookings() {
        assertThat(newLocation().bookingCapacityPerSlot()).isZero();
        assertThat(newLocation().takesBookings()).isFalse();
    }

    @Test
    void settingASeatingCapacityStartsTakingBookings() {
        var location = newLocation();

        location.changeBookingCapacity(40);

        assertThat(location.bookingCapacityPerSlot()).isEqualTo(40);
        assertThat(location.takesBookings()).isTrue();
    }

    @Test
    void settingTheCapacityToZeroStopsBookings() {
        var location = newLocation();
        location.changeBookingCapacity(40);

        location.changeBookingCapacity(0);

        assertThat(location.takesBookings()).isFalse();
    }

    @Test
    void theCapacityMustBeBetweenZeroAndTheMaximum() {
        var location = newLocation();

        assertThatThrownBy(() -> location.changeBookingCapacity(-1)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> location.changeBookingCapacity(Location.MAX_BOOKING_CAPACITY + 1))
            .isInstanceOf(IllegalArgumentException.class);
        location.changeBookingCapacity(Location.MAX_BOOKING_CAPACITY);
        assertThat(location.bookingCapacityPerSlot()).isEqualTo(Location.MAX_BOOKING_CAPACITY);
    }
}
