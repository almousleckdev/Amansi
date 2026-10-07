package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DeliveryAddressTests {

    private static final GeoPoint PIN = GeoPoint.of(12.6392, -8.0029);

    @Test
    void textIsTrimmedAndBlankOptionalsBecomeAbsent() {
        var address = new DeliveryAddress(PIN, "  blue gate  ", "  Home  ", "   ");

        assertThat(address.landmark()).isEqualTo("blue gate");
        assertThat(address.label()).isEqualTo("Home");
        assertThat(address.note()).isNull();
    }

    @Test
    void optionalFieldsMayBeNull() {
        var address = new DeliveryAddress(PIN, "blue gate", null, null);

        assertThat(address.label()).isNull();
        assertThat(address.note()).isNull();
    }

    @Test
    void landmarkMustBeThreeToTwoHundredCharacters() {
        assertThat(new DeliveryAddress(PIN, "abc", null, null).landmark()).isEqualTo("abc");
        assertThat(new DeliveryAddress(PIN, "x".repeat(200), null, null).landmark()).hasSize(200);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "ab", null, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "   ", null, null)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "x".repeat(201), null, null)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void labelAndNoteHaveTheirLimits() {
        assertThat(new DeliveryAddress(PIN, "blue gate", "x".repeat(50), null).label()).hasSize(50);
        assertThat(new DeliveryAddress(PIN, "blue gate", null, "x".repeat(200)).note()).hasSize(200);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "blue gate", "x".repeat(51), null))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(PIN, "blue gate", null, "x".repeat(201)))
            .isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void nonFiniteCoordinatesAreRejected() {
        assertThatThrownBy(() -> new DeliveryAddress(GeoPoint.of(Double.NaN, -8.0), "blue gate", null, null))
            .isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DeliveryAddress(GeoPoint.of(12.0, Double.NaN), "blue gate", null, null))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
