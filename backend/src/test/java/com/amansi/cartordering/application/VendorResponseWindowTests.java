package com.amansi.cartordering.application;

import org.junit.jupiter.api.Test;

import java.time.Duration;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class VendorResponseWindowTests {

    @Test
    void theWindowIsTheConfiguredNumberOfMinutes() {
        assertThat(new VendorResponseWindow(15).duration()).isEqualTo(Duration.ofMinutes(15));
        assertThat(new VendorResponseWindow(1).duration()).isEqualTo(Duration.ofMinutes(1));
    }

    @Test
    void aWindowBelowOneMinuteIsRefused() {
        assertThatThrownBy(() -> new VendorResponseWindow(0)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new VendorResponseWindow(-5)).isInstanceOf(IllegalArgumentException.class);
    }
}
