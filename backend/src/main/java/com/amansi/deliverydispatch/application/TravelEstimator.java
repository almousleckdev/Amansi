package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.stereotype.Component;

@Component
class TravelEstimator {

    private final DispatchPolicy policy;

    TravelEstimator(DispatchPolicy policy) {
        this.policy = policy;
    }

    TravelLeg legOf(long distanceMeters) {
        return new TravelLeg(distanceMeters, policy.minutesFor(distanceMeters));
    }

    TravelLeg legBetween(GeoPoint from, GeoPoint to) {
        return legOf(from.distanceMetersTo(to));
    }
}
