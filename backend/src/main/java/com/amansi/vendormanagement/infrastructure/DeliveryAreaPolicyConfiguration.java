package com.amansi.vendormanagement.infrastructure;

import com.amansi.vendormanagement.domain.DeliveryAreaPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.env.Environment;
import org.springframework.core.env.Profiles;

@Configuration
class DeliveryAreaPolicyConfiguration {

    @Bean
    DeliveryAreaPolicy deliveryAreaPolicy(
            @Value("${amansi.storefront.enforce-delivery-area:true}") boolean enforced, Environment environment) {
        if (!enforced && environment.acceptsProfiles(Profiles.of("prod"))) {
            throw new IllegalStateException(
                "amansi.storefront.enforce-delivery-area must stay true when the prod profile is active");
        }
        return new DeliveryAreaPolicy(enforced);
    }
}
