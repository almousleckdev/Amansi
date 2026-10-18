package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface DriverLocationStore {

    boolean report(UUID driverId, DriverFix fix);

    Optional<DriverPosition> positionOf(UUID driverId);

    List<NearbyDriver> nearest(GeoPoint around, double radiusMeters, int limit);

    void forget(UUID driverId);
}
