package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.client.RestClient;
import tools.jackson.databind.JsonNode;

import java.util.ArrayList;
import java.util.Optional;

class OsrmRoutePlanner implements RoutePlanner {

    private static final Logger log = LoggerFactory.getLogger(OsrmRoutePlanner.class);

    private final RestClient client;

    OsrmRoutePlanner(RestClient client) {
        this.client = client;
    }

    @Override
    public Optional<RoadRoute> plan(GeoPoint from, GeoPoint to) {
        try {
            var body = client.get()
                .uri("/route/v1/driving/{fromLongitude},{fromLatitude};{toLongitude},{toLatitude}"
                        + "?overview=full&geometries=geojson",
                    from.longitude(), from.latitude(), to.longitude(), to.latitude())
                .retrieve()
                .body(JsonNode.class);
            return Optional.ofNullable(body).flatMap(OsrmRoutePlanner::routeOf);
        } catch (RuntimeException exception) {
            log.warn("road route lookup failed: {}", exception.getMessage());
            return Optional.empty();
        }
    }

    private static Optional<RoadRoute> routeOf(JsonNode body) {
        var routes = body.path("routes");
        if (!"Ok".equals(body.path("code").asString()) || !routes.isArray() || routes.isEmpty()) {
            return Optional.empty();
        }
        var route = routes.get(0);
        var points = new ArrayList<GeoPoint>();
        for (var coordinate : route.path("geometry").path("coordinates")) {
            points.add(GeoPoint.of(coordinate.get(1).asDouble(), coordinate.get(0).asDouble()));
        }
        if (points.size() < 2) {
            return Optional.empty();
        }
        var minutes = Math.max(1, (int) Math.ceil(route.path("duration").asDouble() / 60));
        return Optional.of(new RoadRoute(
            RoutePointThinner.thin(points), Math.round(route.path("distance").asDouble()), minutes));
    }
}
