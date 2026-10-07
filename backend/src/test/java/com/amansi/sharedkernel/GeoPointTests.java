package com.amansi.sharedkernel;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;

class GeoPointTests {

    @Test
    void theDistanceToThePointItselfIsZero() {
        var bamako = GeoPoint.of(12.6392, -8.0029);

        assertThat(bamako.distanceMetersTo(bamako)).isZero();
    }

    @Test
    void oneDegreeOfLatitudeIsAboutOneHundredElevenKilometres() {
        var south = GeoPoint.of(12.0, -8.0);
        var north = GeoPoint.of(13.0, -8.0);

        assertThat(south.distanceMetersTo(north)).isBetween(111_000L, 111_400L);
    }

    @Test
    void theDistanceIsTheSameInBothDirections() {
        var airport = GeoPoint.of(12.5335, -7.9499);
        var centre = GeoPoint.of(12.6392, -8.0029);

        assertThat(airport.distanceMetersTo(centre)).isEqualTo(centre.distanceMetersTo(airport));
    }
}
