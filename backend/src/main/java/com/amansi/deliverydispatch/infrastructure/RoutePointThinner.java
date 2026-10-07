package com.amansi.deliverydispatch.infrastructure;

import com.amansi.sharedkernel.GeoPoint;

import java.util.ArrayList;
import java.util.List;

final class RoutePointThinner {

    private static final int MAX_POINTS = 250;

    private RoutePointThinner() {
    }

    static List<GeoPoint> thin(List<GeoPoint> points) {
        if (points.size() <= MAX_POINTS) {
            return points;
        }
        var stride = (double) (points.size() - 1) / (MAX_POINTS - 1);
        var thinned = new ArrayList<GeoPoint>(MAX_POINTS);
        for (var i = 0; i < MAX_POINTS - 1; i++) {
            thinned.add(points.get((int) Math.round(i * stride)));
        }
        thinned.add(points.getLast());
        return thinned;
    }
}
