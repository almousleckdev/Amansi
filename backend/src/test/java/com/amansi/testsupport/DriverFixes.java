package com.amansi.testsupport;

import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.sharedkernel.GeoPoint;

import java.time.Clock;
import java.time.Instant;
import java.util.concurrent.atomic.AtomicLong;
import java.util.function.Supplier;

public final class DriverFixes {

    private static final double ACCURACY_METERS = 10;
    private static final long STEP_SECONDS = 2;

    private final Supplier<Clock> clock;
    private final AtomicLong sequence = new AtomicLong();

    public DriverFixes(Supplier<Clock> clock) {
        this.clock = clock;
    }

    public DriverFix at(GeoPoint point) {
        return new DriverFix(point, ACCURACY_METERS, nextInstant(), null, null, false);
    }

    public Instant nextInstant() {
        return clock.get().instant().plusSeconds(sequence.incrementAndGet() * STEP_SECONDS);
    }
}
