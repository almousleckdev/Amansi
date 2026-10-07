package com.amansi.deliverydispatch.interfaces;

import com.amansi.sharedkernel.GeoPoint;

public record RoutePointResponse(double latitude, double longitude) {

    static RoutePointResponse from(GeoPoint point) {
        return new RoutePointResponse(point.latitude(), point.longitude());
    }
}
