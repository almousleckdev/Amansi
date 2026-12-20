package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class LocationFixPolicyTests {

    private static final GeoPoint POINT = GeoPoint.of(12.65, -8.0);
    private static final Instant NOW = Instant.parse("2026-10-18T10:00:00Z");

    private static DriverFix fix(double accuracy, Instant recordedAt, boolean mocked) {
        return new DriverFix(POINT, accuracy, recordedAt, null, null, mocked);
    }

    @Test
    void aSimulatedLocationIsRefused() {
        assertThatThrownBy(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW, true), NOW))
            .isInstanceOf(LocationMockedException.class)
            .extracting("code").isEqualTo("LOCATION_MOCKED");
    }

    @Test
    void aFixWithinTheClockToleranceIsTrusted() {
        assertThatCode(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW.minusSeconds(120), false), NOW))
            .doesNotThrowAnyException();
        assertThatCode(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW.plusSeconds(120), false), NOW))
            .doesNotThrowAnyException();
    }

    @Test
    void aFixFurtherFromTheServerClockThanTheToleranceIsRefused() {
        assertThatThrownBy(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW.minusSeconds(121), false), NOW))
            .isInstanceOf(LocationClockSkewException.class)
            .extracting("code").isEqualTo("LOCATION_CLOCK_SKEW");
        assertThatThrownBy(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW.plusSeconds(121), false), NOW))
            .isInstanceOf(LocationClockSkewException.class);
    }

    @Test
    void aMockedFixIsRefusedBeforeTheClockIsLookedAt() {
        assertThatThrownBy(() -> LocationFixPolicy.requireTrustworthy(fix(5, NOW.minusSeconds(900), true), NOW))
            .isInstanceOf(LocationMockedException.class);
    }

    @Test
    void aFixIsAccurateEnoughUpToOneHundredMeters() {
        assertThat(LocationFixPolicy.isAccurateEnough(fix(100, NOW, false))).isTrue();
        assertThat(LocationFixPolicy.isAccurateEnough(fix(100.01, NOW, false))).isFalse();
        assertThat(LocationFixPolicy.isAccurateEnough(fix(0.5, NOW, false))).isTrue();
    }
}
