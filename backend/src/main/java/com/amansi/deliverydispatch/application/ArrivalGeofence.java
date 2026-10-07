package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.DriverLocationStore;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.stereotype.Component;

import java.util.Map;
import java.util.UUID;

@Component
class ArrivalGeofence {

    static final String NOT_AT_PICKUP_CODE = "NOT_AT_PICKUP";
    static final String NOT_AT_DROPOFF_CODE = "NOT_AT_DROPOFF";
    static final String LOCATION_UNAVAILABLE_CODE = "LOCATION_UNAVAILABLE";

    private final DriverLocationStore locations;
    private final DispatchPolicy policy;

    ArrivalGeofence(DriverLocationStore locations, DispatchPolicy policy) {
        this.locations = locations;
        this.policy = policy;
    }

    void requireAtPickup(UUID driverId, DeliveryTask task) {
        requireWithinRadius(driverId, task.pickup().point(), NOT_AT_PICKUP_CODE, "you are not at the restaurant yet");
    }

    void requireAtDropoff(UUID driverId, DeliveryTask task) {
        requireWithinRadius(driverId, task.dropoff().point(), NOT_AT_DROPOFF_CODE, "you are not at the delivery address yet");
    }

    private void requireWithinRadius(UUID driverId, GeoPoint target, String code, String message) {
        if (!policy.checksArrivalLocation()) {
            return;
        }
        var position = locations.positionOf(driverId).orElseThrow(() -> new ConflictException(
            "your location is not available, check that location sharing is on", LOCATION_UNAVAILABLE_CODE, Map.of()));
        var distance = position.point().distanceMetersTo(target);
        if (distance > policy.arrivalRadiusMeters()) {
            throw new ConflictException(message, code, Map.of("distanceMeters", distance));
        }
    }
}
