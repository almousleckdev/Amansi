package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DriverFix;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.deliverydispatch.domain.NearbyDriver;
import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

record FixedLocationStore(@Nullable GeoPoint position) implements DriverLocationStore {

    @Override
    public boolean report(UUID driverId, DriverFix fix) {
        return true;
    }

    @Override
    public Optional<DriverPosition> positionOf(UUID driverId) {
        return Optional.ofNullable(position).map(point -> new DriverPosition(point, Instant.now()));
    }

    @Override
    public List<NearbyDriver> nearest(GeoPoint around, double radiusMeters, int limit) {
        return List.of();
    }

    @Override
    public void forget(UUID driverId) {
    }
}
