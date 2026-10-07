package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;

import java.time.Clock;
import java.time.Duration;
import java.util.Optional;
import java.util.concurrent.ConcurrentHashMap;

class CachedRoutePlanner implements RoutePlanner {

    private static final Duration FAILURE_LIFETIME = Duration.ofSeconds(10);
    private static final int MAX_ENTRIES = 1000;
    private static final double COORDINATE_PRECISION = 1e4;

    private final RoutePlanner delegate;
    private final Duration lifetime;
    private final Clock clock;
    private final ConcurrentHashMap<String, CachedRoutePlannerEntry> entries = new ConcurrentHashMap<>();

    CachedRoutePlanner(RoutePlanner delegate, Duration lifetime, Clock clock) {
        this.delegate = delegate;
        this.lifetime = lifetime;
        this.clock = clock;
    }

    @Override
    public Optional<RoadRoute> plan(GeoPoint from, GeoPoint to) {
        var now = clock.instant();
        var key = keyOf(from) + ">" + keyOf(to);
        var cached = entries.get(key);
        if (cached != null && cached.expiresAt().isAfter(now)) {
            return cached.route();
        }
        var planned = delegate.plan(from, to);
        if (entries.size() >= MAX_ENTRIES) {
            entries.clear();
        }
        entries.put(key, new CachedRoutePlannerEntry(planned, now.plus(planned.isPresent() ? lifetime : FAILURE_LIFETIME)));
        return planned;
    }

    private static String keyOf(GeoPoint point) {
        return Math.round(point.latitude() * COORDINATE_PRECISION) + ","
            + Math.round(point.longitude() * COORDINATE_PRECISION);
    }

}
