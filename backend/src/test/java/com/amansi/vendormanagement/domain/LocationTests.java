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
}
