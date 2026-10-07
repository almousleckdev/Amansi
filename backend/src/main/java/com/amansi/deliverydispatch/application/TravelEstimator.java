package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.stereotype.Component;

import java.util.Optional;

@Component
class TravelEstimator {

    private final DispatchPolicy policy;
    private final RoutePlanner routes;

    TravelEstimator(DispatchPolicy policy, RoutePlanner routes) {
        this.policy = policy;
        this.routes = routes;
    }

    TravelLeg legOf(long distanceMeters) {
        return new TravelLeg(distanceMeters, policy.minutesFor(distanceMeters));
    }

    TravelLeg legBetween(GeoPoint from, GeoPoint to) {
        return legOf(from.distanceMetersTo(to));
    }

    Optional<RoadRoute> routeBetween(GeoPoint from, GeoPoint to) {
        return routes.plan(from, to);
    }

    TravelLeg legAlong(RoadRoute route) {
        return new TravelLeg(route.distanceMeters(), route.minutes());
    }
}
