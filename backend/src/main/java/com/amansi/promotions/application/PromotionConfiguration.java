package com.amansi.promotions.application;

import com.amansi.promotions.domain.ApprovalPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
class PromotionConfiguration {

    @Bean
    ApprovalPolicy approvalPolicy(
            @Value("${amansi.promotions.approval.max-percentage-basis-points:3000}") long maxPercentageBasisPoints,
            @Value("${amansi.promotions.approval.max-fixed-amount:5000}") long maxFixedAmount,
            @Value("${amansi.promotions.approval.require-per-customer-limit:true}") boolean requirePerCustomerLimit) {
        return new ApprovalPolicy(maxPercentageBasisPoints, maxFixedAmount, requirePerCustomerLimit);
    }
}
