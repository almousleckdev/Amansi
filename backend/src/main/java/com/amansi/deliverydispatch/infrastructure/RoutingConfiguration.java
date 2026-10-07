package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoutePlanner;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.HttpHeaders;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

import java.net.http.HttpClient;
import java.time.Clock;
import java.time.Duration;

@Configuration
class RoutingConfiguration {

    private static final Duration TIMEOUT = Duration.ofSeconds(4);
    private static final Duration CACHE_LIFETIME = Duration.ofSeconds(45);

    @Bean
    RoutePlanner routePlanner(
            @Value("${amansi.routing.provider:osrm}") String provider,
            @Value("${amansi.routing.osrm-url:https://router.project-osrm.org}") String osrmUrl,
            @Value("${amansi.routing.google-api-key:}") String googleApiKey,
            Clock clock) {
        var planner = switch (provider) {
            case "none" -> new NoRoutePlanner();
            case "google" -> new GoogleRoutesPlanner(clientFor("https://routes.googleapis.com"), requireKey(googleApiKey));
            case "osrm" -> new OsrmRoutePlanner(clientFor(osrmUrl));
            default -> throw new IllegalStateException("unknown routing provider: " + provider);
        };
        return provider.equals("none") ? planner : new CachedRoutePlanner(planner, CACHE_LIFETIME, clock);
    }

    private static String requireKey(String key) {
        if (key.isBlank()) {
            throw new IllegalStateException("amansi.routing.google-api-key is required for the google provider");
        }
        return key;
    }

    private static RestClient clientFor(String baseUrl) {
        var factory = new JdkClientHttpRequestFactory(HttpClient.newBuilder().connectTimeout(TIMEOUT).build());
        factory.setReadTimeout(TIMEOUT);
        return RestClient.builder()
            .baseUrl(baseUrl)
            .requestFactory(factory)
            .defaultHeader(HttpHeaders.ACCEPT_ENCODING, "identity")
            .build();
    }
}
