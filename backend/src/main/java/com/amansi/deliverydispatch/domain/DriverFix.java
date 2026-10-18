package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record DriverFix(
    GeoPoint point,
    double accuracyMeters,
    Instant recordedAt,
    @Nullable Double speedMetersPerSecond,
    @Nullable Double headingDegrees,
    boolean mocked) {

    public DriverFix {
        if (!(accuracyMeters > 0)) {
            throw new IllegalArgumentException("the accuracy must be greater than zero");
        }
        if (speedMetersPerSecond != null && speedMetersPerSecond < 0) {
            throw new IllegalArgumentException("the speed cannot be negative");
        }
        if (headingDegrees != null && (headingDegrees < 0 || headingDegrees > 360)) {
            throw new IllegalArgumentException("the heading must be between 0 and 360 degrees");
        }
    }
}
