package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;

import java.util.Optional;

class NoRoutePlanner implements RoutePlanner {

    @Override
    public Optional<RoadRoute> plan(GeoPoint from, GeoPoint to) {
        return Optional.empty();
    }
}
