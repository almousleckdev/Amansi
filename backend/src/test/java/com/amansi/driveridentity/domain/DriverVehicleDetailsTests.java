package com.amansi.driveridentity.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverVehicleDetailsTests {

    @Test
    void rejectsANullVehicleType() {
        assertThatThrownBy(() -> new DriverVehicleDetails(null, "AB-1234", "Blue"))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void bicyclesDoNotRequireRegistration() {
        var vehicle = new DriverVehicleDetails(VehicleType.BICYCLE, null, null);

        assertThat(vehicle.requiresRegistration()).isFalse();
    }

    @Test
    void carsRequireRegistration() {
        var vehicle = new DriverVehicleDetails(VehicleType.CAR, null, null);

        assertThat(vehicle.requiresRegistration()).isTrue();
    }
}
