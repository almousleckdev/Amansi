package com.amansi.deliverydispatch.domain;

import java.time.Duration;

public record DispatchPolicy(
    double radiusMeters,
    Duration offerLifetime,
    int maxOffers,
    Duration noDriverTimeout,
    Duration heartbeatTimeout,
    int maxCodeFailures,
    double averageSpeedKmh,
    double arrivalRadiusMeters) {

    public DispatchPolicy {
        if (arrivalRadiusMeters < 0) {
            throw new IllegalArgumentException("the arrival radius cannot be negative");
        }
        if (radiusMeters <= 0 || maxOffers < 1 || maxCodeFailures < 1 || averageSpeedKmh <= 0) {
            throw new IllegalArgumentException("dispatch limits must be positive");
        }
        if (offerLifetime.isNegative() || offerLifetime.isZero()
                || noDriverTimeout.isNegative() || noDriverTimeout.isZero()
                || heartbeatTimeout.isNegative() || heartbeatTimeout.isZero()) {
            throw new IllegalArgumentException("dispatch durations must be positive");
        }
    }

    public boolean checksArrivalLocation() {
        return arrivalRadiusMeters > 0;
    }

    public int minutesFor(long distanceMeters) {
        var hours = distanceMeters / 1000.0 / averageSpeedKmh;
        return Math.max(1, (int) Math.ceil(hours * 60));
    }
}
