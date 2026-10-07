package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.WithdrawalPolicy;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
class WithdrawalConfiguration {

    @Bean
    WithdrawalPolicy withdrawalPolicy(
            @Value("${amansi.payouts.minimum-withdrawal:1000}") long minimum,
            @Value("${amansi.payouts.account-change-cooldown:PT24H}") Duration accountChangeCooldown) {
        return new WithdrawalPolicy(minimum, accountChangeCooldown);
    }
}
