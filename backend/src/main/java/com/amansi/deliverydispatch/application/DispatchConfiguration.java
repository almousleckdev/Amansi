package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DispatchPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;

import java.time.Duration;

@Configuration
class DispatchConfiguration {

    @Bean
    DispatchPolicy dispatchPolicy(
            @Value("${amansi.dispatch.radius-meters:10000}") double radiusMeters,
            @Value("${amansi.dispatch.offer-lifetime:PT30S}") Duration offerLifetime,
            @Value("${amansi.dispatch.max-offers:3}") int maxOffers,
            @Value("${amansi.dispatch.no-driver-timeout:PT10M}") Duration noDriverTimeout,
            @Value("${amansi.dispatch.heartbeat-timeout:PT90S}") Duration heartbeatTimeout,
            @Value("${amansi.dispatch.max-code-failures:3}") int maxCodeFailures,
            @Value("${amansi.dispatch.average-speed-kmh:20}") double averageSpeedKmh,
            @Value("${amansi.dispatch.arrival-radius-meters:200}") double arrivalRadiusMeters,
            Environment environment) {
        if (arrivalRadiusMeters <= 0 && environment.acceptsProfiles(Profiles.of("prod"))) {
            throw new IllegalStateException(
                "amansi.dispatch.arrival-radius-meters must be greater than zero when the prod profile is active");
        }
        return new DispatchPolicy(
            radiusMeters, offerLifetime, maxOffers, noDriverTimeout, heartbeatTimeout, maxCodeFailures,
            averageSpeedKmh, arrivalRadiusMeters);
    }
}
