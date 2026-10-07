package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.SubscriptionPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class SubscriptionConfiguration {

    @Bean
    SubscriptionPolicy subscriptionPolicy(
            @Value("${amansi.subscription.monthly-fee:10000}") long monthlyFee,
            @Value("${amansi.subscription.grace-days:3}") int graceDays,
            @Value("${amansi.subscription.first-period-months:1}") int firstPeriodMonths) {
        return new SubscriptionPolicy(monthlyFee, graceDays, firstPeriodMonths);
    }
}
