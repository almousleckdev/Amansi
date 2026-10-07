package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.GeoPoint;

import java.util.List;

public record RoadRoute(List<GeoPoint> points, long distanceMeters, int minutes) {

    public RoadRoute {
        points = List.copyOf(points);
    }
}
