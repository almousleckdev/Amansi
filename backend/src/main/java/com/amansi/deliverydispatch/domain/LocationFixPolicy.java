package com.amansi.deliverydispatch.domain;

import java.time.Duration;
import java.time.Instant;

public final class LocationFixPolicy {

    public static final double MAX_ACCURACY_METERS = 100;
    public static final Duration MAX_CLOCK_SKEW = Duration.ofSeconds(120);
    public static final Duration MIN_INTERVAL = Duration.ofSeconds(1);

    private LocationFixPolicy() {
    }

    public static void requireTrustworthy(DriverFix fix, Instant now) {
        if (fix.mocked()) {
            throw new LocationMockedException();
        }
        if (Duration.between(fix.recordedAt(), now).abs().compareTo(MAX_CLOCK_SKEW) > 0) {
            throw new LocationClockSkewException();
        }
    }

    public static boolean isAccurateEnough(DriverFix fix) {
        return fix.accuracyMeters() <= MAX_ACCURACY_METERS;
    }
}
