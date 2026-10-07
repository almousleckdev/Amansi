package com.amansi.deliverydispatch.infrastructure;

import com.amansi.cartordering.application.RoadDistanceQuery;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;
import org.springframework.stereotype.Component;

import java.util.OptionalLong;

@Component
class RoutedRoadDistance implements RoadDistanceQuery {

    private final RoutePlanner planner;

    RoutedRoadDistance(RoutePlanner planner) {
        this.planner = planner;
    }

    @Override
    public OptionalLong metersBetween(GeoPoint from, GeoPoint to) {
        return planner.plan(from, to)
            .map(route -> OptionalLong.of(route.distanceMeters()))
            .orElseGet(OptionalLong::empty);
    }
}
