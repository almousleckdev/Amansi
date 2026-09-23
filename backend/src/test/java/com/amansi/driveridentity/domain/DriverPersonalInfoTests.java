package com.amansi.driveridentity.domain;

import org.junit.jupiter.api.Test;

import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverPersonalInfoTests {

    @Test
    void rejectsABlankFirstName() {
        assertThatThrownBy(() -> new DriverPersonalInfo(" ", "Traore", "Bamako", "Bamako"))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessageContaining("first name");
    }

    @Test
    void rejectsANullCity() {
        assertThatThrownBy(() -> new DriverPersonalInfo("Ibrahim", "Traore", "Bamako", null))
            .isInstanceOf(IllegalArgumentException.class)
            .hasMessageContaining("city");
    }
}
