package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.RoadRoute;
import org.jspecify.annotations.Nullable;

import java.util.List;

final class RoadRouteMapper {

    private RoadRouteMapper() {
    }

    static List<RoutePointResponse> pointsOf(@Nullable RoadRoute route) {
        return route == null ? List.of() : route.points().stream().map(RoutePointResponse::from).toList();
    }
}
