package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import com.amansi.deliverydispatch.domain.RoutePlanner;
import com.amansi.sharedkernel.GeoPoint;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.web.client.RestClient;
import tools.jackson.databind.JsonNode;

import java.util.Map;
import java.util.Optional;

class GoogleRoutesPlanner implements RoutePlanner {

    private static final Logger log = LoggerFactory.getLogger(GoogleRoutesPlanner.class);
    private static final String FIELD_MASK = "routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline";

    private final RestClient client;
    private final String apiKey;

    GoogleRoutesPlanner(RestClient client, String apiKey) {
        this.client = client;
        this.apiKey = apiKey;
    }

    @Override
    public Optional<RoadRoute> plan(GeoPoint from, GeoPoint to) {
        try {
            var body = client.post()
                .uri("/directions/v2:computeRoutes")
                .header("X-Goog-Api-Key", apiKey)
                .header("X-Goog-FieldMask", FIELD_MASK)
                .body(Map.of(
                    "origin", waypoint(from),
                    "destination", waypoint(to),
                    "travelMode", "DRIVE"))
                .retrieve()
                .body(JsonNode.class);
            return Optional.ofNullable(body).flatMap(GoogleRoutesPlanner::routeOf);
        } catch (RuntimeException exception) {
            log.warn("road route lookup failed: {}", exception.getMessage());
            return Optional.empty();
        }
    }

    private static Map<String, Object> waypoint(GeoPoint point) {
        return Map.of("location", Map.of("latLng", Map.of("latitude", point.latitude(), "longitude", point.longitude())));
    }

    private static Optional<RoadRoute> routeOf(JsonNode body) {
        var routes = body.path("routes");
        if (!routes.isArray() || routes.isEmpty()) {
            return Optional.empty();
        }
        var route = routes.get(0);
        var encoded = route.path("polyline").path("encodedPolyline").asString();
        if (encoded.isEmpty()) {
            return Optional.empty();
        }
        var points = EncodedPolyline.decode(encoded);
        if (points.size() < 2) {
            return Optional.empty();
        }
        var seconds = Double.parseDouble(route.path("duration").asString("0s").replace("s", ""));
        return Optional.of(new RoadRoute(
            RoutePointThinner.thin(points), route.path("distanceMeters").asLong(),
            Math.max(1, (int) Math.ceil(seconds / 60))));
    }
}
