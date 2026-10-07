package com.amansi.cartordering.domain;

import java.time.Duration;
import java.time.Instant;
import java.util.Optional;

public class ArrivalEstimator {

    private final double averageSpeedKmh;
    private final Duration window;

    public ArrivalEstimator(double averageSpeedKmh, Duration window) {
        if (averageSpeedKmh <= 0 || window.isNegative() || window.isZero()) {
            throw new IllegalArgumentException("arrival estimation limits must be positive");
        }
        this.averageSpeedKmh = averageSpeedKmh;
        this.window = window;
    }

    public Optional<ArrivalEstimate> estimate(Order order, Instant now) {
        var readyAt = order.estimatedReadyAt();
        if (readyAt == null || !order.status().awaitsRider()) {
            return Optional.empty();
        }
        var departure = readyAt.isAfter(now) ? readyAt : now;
        var earliest = departure.plus(travelTime(order.quote().distanceMeters()));
        return Optional.of(new ArrivalEstimate(earliest, earliest.plus(window)));
    }

    private Duration travelTime(long distanceMeters) {
        var minutes = (int) Math.ceil(distanceMeters / 1000.0 / averageSpeedKmh * 60);
        return Duration.ofMinutes(Math.max(1, minutes));
    }
}
