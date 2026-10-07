package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DropoffPoint;
import com.amansi.deliverydispatch.domain.PickupPoint;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Money;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class ArrivalGeofenceTests {

    private static final GeoPoint RESTAURANT = GeoPoint.of(12.6392, -8.0029);
    private static final GeoPoint HOME = GeoPoint.of(12.6700, -7.9900);
    private static final GeoPoint NEAR_RESTAURANT = GeoPoint.of(12.6396, -8.0029);
    private static final GeoPoint ONE_KM_FROM_RESTAURANT = GeoPoint.of(12.6482, -8.0029);

    private final UUID driver = UUID.randomUUID();

    private static DispatchPolicy policy(double arrivalRadius) {
        return new DispatchPolicy(
            10_000, Duration.ofSeconds(30), 3, Duration.ofMinutes(10), Duration.ofSeconds(90), 3, 20, arrivalRadius);
    }

    private static DeliveryTask task() {
        var now = Instant.parse("2026-10-07T12:00:00Z");
        return DeliveryTask.create(
            UUID.randomUUID(), UUID.randomUUID(), UUID.randomUUID(), "AMS-GEO00001", "1234",
            new PickupPoint("Le Jardin", "Avenue", "+22370000001", RESTAURANT),
            new DropoffPoint(HOME, "gate", null, null, null, null, null, null, null),
            2, 4000, Money.zero(CurrencyCode.XOF), Money.zero(CurrencyCode.XOF), now);
    }

    private ArrivalGeofence geofenceWith(double radius, GeoPoint at) {
        return new ArrivalGeofence(new FixedLocationStore(at), policy(radius));
    }

    @Test
    void aRiderAtTheRestaurantMayConfirmArrivingThere() {
        assertThatCode(() -> geofenceWith(200, NEAR_RESTAURANT).requireAtPickup(driver, task())).doesNotThrowAnyException();
    }

    @Test
    void aRiderOneKilometreAwayCannotConfirmArrivingAtTheRestaurant() {
        assertThatThrownBy(() -> geofenceWith(200, ONE_KM_FROM_RESTAURANT).requireAtPickup(driver, task()))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> assertThat(conflict.code()).isEqualTo("NOT_AT_PICKUP"));
    }

    @Test
    void aRiderAtTheRestaurantCannotConfirmArrivingAtTheCustomer() {
        assertThatThrownBy(() -> geofenceWith(200, NEAR_RESTAURANT).requireAtDropoff(driver, task()))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> assertThat(conflict.code()).isEqualTo("NOT_AT_DROPOFF"));
    }

    @Test
    void aRiderWithoutAFreshLocationCannotConfirmArriving() {
        var geofence = new ArrivalGeofence(new FixedLocationStore(null), policy(200));

        assertThatThrownBy(() -> geofence.requireAtPickup(driver, task()))
            .isInstanceOfSatisfying(ConflictException.class, conflict -> assertThat(conflict.code()).isEqualTo("LOCATION_UNAVAILABLE"));
    }

    @Test
    void aZeroRadiusSwitchesTheCheckOffForDevelopment() {
        assertThatCode(() -> geofenceWith(0, ONE_KM_FROM_RESTAURANT).requireAtPickup(driver, task())).doesNotThrowAnyException();
        assertThatCode(() -> geofenceWith(0, ONE_KM_FROM_RESTAURANT).requireAtDropoff(driver, task())).doesNotThrowAnyException();
    }
}
