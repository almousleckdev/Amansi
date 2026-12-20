package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.junit.jupiter.api.Test;

import java.time.Instant;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatCode;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class DriverFixTests {

    private static final GeoPoint POINT = GeoPoint.of(12.65, -8.0);
    private static final Instant AT = Instant.parse("2026-10-18T10:00:00Z");

    @Test
    void aFixNeedsAnAccuracyGreaterThanZero() {
        assertThatThrownBy(() -> new DriverFix(POINT, 0, AT, null, null, false)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DriverFix(POINT, -3, AT, null, null, false)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DriverFix(POINT, Double.NaN, AT, null, null, false)).isInstanceOf(IllegalArgumentException.class);
    }

    @Test
    void theSpeedCannotBeNegative() {
        assertThatThrownBy(() -> new DriverFix(POINT, 5, AT, -0.1, null, false)).isInstanceOf(IllegalArgumentException.class);
        assertThatCode(() -> new DriverFix(POINT, 5, AT, 0.0, null, false)).doesNotThrowAnyException();
    }

    @Test
    void theHeadingStaysBetweenZeroAndThreeHundredSixtyDegrees() {
        assertThatThrownBy(() -> new DriverFix(POINT, 5, AT, null, -1.0, false)).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> new DriverFix(POINT, 5, AT, null, 360.1, false)).isInstanceOf(IllegalArgumentException.class);
        assertThatCode(() -> new DriverFix(POINT, 5, AT, null, 360.0, false)).doesNotThrowAnyException();
        assertThatCode(() -> new DriverFix(POINT, 5, AT, null, 0.0, false)).doesNotThrowAnyException();
    }

    @Test
    void optionalMeasuresMayBeAbsent() {
        var fix = new DriverFix(POINT, 5, AT, null, null, false);

        assertThat(fix.speedMetersPerSecond()).isNull();
        assertThat(fix.headingDegrees()).isNull();
    }
}
