package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.MutableClock;
import org.junit.jupiter.api.Test;

import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.concurrent.atomic.AtomicInteger;

import static org.assertj.core.api.Assertions.assertThat;

class CachedRoutePlannerTests {

    private static final Instant NOW = Instant.parse("2026-10-05T12:00:00Z");
    private static final GeoPoint FROM = GeoPoint.of(12.6347, -8.0169);
    private static final GeoPoint TO = GeoPoint.of(12.645, -8.03);
    private static final RoadRoute ROUTE = new RoadRoute(List.of(FROM, TO), 3149, 8);

    private final AtomicInteger calls = new AtomicInteger();
    private final MutableClock clock = new MutableClock(NOW);
    private boolean available = true;

    private final RoutePlanner delegate = (from, to) -> {
        calls.incrementAndGet();
        return available ? Optional.of(ROUTE) : Optional.empty();
    };

    private final CachedRoutePlanner planner = new CachedRoutePlanner(delegate, Duration.ofSeconds(45), clock);

    @Test
    void theSameLegWithinTheLifetimeIsPlannedOnce() {
        planner.plan(FROM, TO);
        planner.plan(FROM, TO);

        assertThat(calls).hasValue(1);
    }

    @Test
    void positionsAFewMetresApartShareTheSameRoute() {
        planner.plan(FROM, TO);
        planner.plan(GeoPoint.of(12.63471, -8.01689), TO);

        assertThat(calls).hasValue(1);
    }

    @Test
    void aLegIsPlannedAgainOnceTheLifetimeIsOver() {
        planner.plan(FROM, TO);
        clock.advance(Duration.ofSeconds(46));
        planner.plan(FROM, TO);

        assertThat(calls).hasValue(2);
    }

    @Test
    void aFailedLookupIsRememberedBrieflySoTheServiceIsNotHammered() {
        available = false;
        assertThat(planner.plan(FROM, TO)).isEmpty();
        assertThat(planner.plan(FROM, TO)).isEmpty();
        assertThat(calls).hasValue(1);

        available = true;
        clock.advance(Duration.ofSeconds(11));
        assertThat(planner.plan(FROM, TO)).contains(ROUTE);
        assertThat(calls).hasValue(2);
    }
}
