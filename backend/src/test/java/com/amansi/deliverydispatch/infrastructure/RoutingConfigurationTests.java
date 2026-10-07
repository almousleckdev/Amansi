package com.amansi.deliverydispatch.infrastructure;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.testsupport.MutableClock;
import com.sun.net.httpserver.HttpServer;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.time.Instant;
import java.util.concurrent.atomic.AtomicReference;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class RoutingConfigurationTests {

    private static final String OSRM_BODY = """
        {"code":"Ok","routes":[{"distance":2883.4,"duration":276.2,
         "geometry":{"type":"LineString","coordinates":[[-8.0169,12.6347],[-8.02,12.64],[-8.03,12.645]]}}]}
        """;

    private final AtomicReference<String> acceptEncoding = new AtomicReference<>();
    private final AtomicReference<String> requestedPath = new AtomicReference<>();
    private HttpServer server;

    @BeforeEach
    void anOsrmServer() throws IOException {
        server = HttpServer.create(new InetSocketAddress("localhost", 0), 0);
        server.createContext("/", exchange -> {
            acceptEncoding.set(exchange.getRequestHeaders().getFirst("Accept-Encoding"));
            requestedPath.set(exchange.getRequestURI().toString());
            var body = OSRM_BODY.getBytes(StandardCharsets.UTF_8);
            exchange.getResponseHeaders().add("Content-Type", "application/json;charset=UTF-8");
            exchange.sendResponseHeaders(200, body.length);
            exchange.getResponseBody().write(body);
            exchange.close();
        });
        server.start();
    }

    @AfterEach
    void stopTheServer() {
        server.stop(0);
    }

    private String url() {
        return "http://localhost:" + server.getAddress().getPort();
    }

    @Test
    void plansARoadRouteFromTheOsrmResponse() {
        var planner = new RoutingConfiguration().routePlanner("osrm", url(), "", new MutableClock(Instant.now()));

        var route = planner.plan(GeoPoint.of(12.6347, -8.0169), GeoPoint.of(12.645, -8.03)).orElseThrow();

        assertThat(route.points()).hasSize(3);
        assertThat(route.points().getFirst()).isEqualTo(GeoPoint.of(12.6347, -8.0169));
        assertThat(route.distanceMeters()).isEqualTo(2883);
        assertThat(route.minutes()).isEqualTo(5);
        assertThat(requestedPath.get()).contains("/route/v1/driving/-8.0169,12.6347;-8.03,12.645");
    }

    @Test
    void asksForAnUncompressedResponseBecauseCompressedOnesCouldNotBeRead() {
        var planner = new RoutingConfiguration().routePlanner("osrm", url(), "", new MutableClock(Instant.now()));

        planner.plan(GeoPoint.of(12.6347, -8.0169), GeoPoint.of(12.645, -8.03));

        assertThat(acceptEncoding.get()).isEqualTo("identity");
    }

    @Test
    void noneNeverCallsAnyService() {
        var planner = new RoutingConfiguration().routePlanner("none", url(), "", new MutableClock(Instant.now()));

        assertThat(planner.plan(GeoPoint.of(12.6347, -8.0169), GeoPoint.of(12.645, -8.03))).isEmpty();
        assertThat(requestedPath.get()).isNull();
    }

    @Test
    void theGoogleProviderNeedsAKey() {
        assertThatThrownBy(() -> new RoutingConfiguration().routePlanner("google", url(), " ", new MutableClock(Instant.now())))
            .isInstanceOf(IllegalStateException.class);
    }

    @Test
    void anUnknownProviderIsRefusedAtStartup() {
        assertThatThrownBy(() -> new RoutingConfiguration().routePlanner("mapquest", url(), "", new MutableClock(Instant.now())))
            .isInstanceOf(IllegalStateException.class);
    }
}
