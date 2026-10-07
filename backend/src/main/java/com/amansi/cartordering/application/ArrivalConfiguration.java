package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.ArrivalEstimator;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
class ArrivalConfiguration {

    @Bean
    ArrivalEstimator arrivalEstimator(
            @Value("${amansi.dispatch.average-speed-kmh:20}") double averageSpeedKmh,
            @Value("${amansi.dispatch.arrival-window:PT15M}") Duration window) {
        return new ArrivalEstimator(averageSpeedKmh, window);
    }
}
