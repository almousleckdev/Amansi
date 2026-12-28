package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.NearbyPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class NearbyPolicyConfiguration {

    @Bean
    NearbyPolicy nearbyPolicy(@Value("${amansi.storefront.nearby-radius-meters:10000}") int radiusMeters) {
        return new NearbyPolicy(radiusMeters);
    }
}
