package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;

import java.util.Optional;

public interface RoutePlanner {

    Optional<RoadRoute> plan(GeoPoint from, GeoPoint to);
}
