package com.amansi.referrals.infrastructure;

import com.amansi.referrals.domain.ReferralSettings;
import com.amansi.referrals.domain.ReferralTokenCodec;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import java.time.Duration;

@Configuration
class ReferralSettingsConfiguration {

    @Bean
    ReferralSettings referralSettings(
            @Value("${amansi.referral.invitation-validity:P15D}") Duration invitationValidity,
            @Value("${amansi.referral.max-referrals:5}") int maxReferrals,
            @Value("${amansi.referral.invitation-cooldown:P15D}") Duration invitationCooldown,
            @Value("${amansi.referral.qualification-window:P30D}") Duration qualificationWindow,
            @Value("${amansi.referral.minimum-qualifying-order-minor-units:0}") long minimumQualifyingOrder,
            @Value("${amansi.referral.link-base-url:https://naddinaexpress.com/r}") String linkBaseUrl) {
        return new ReferralSettings(
            invitationValidity, maxReferrals, invitationCooldown, qualificationWindow, minimumQualifyingOrder, linkBaseUrl);
    }

    @Bean
    ReferralTokenCodec referralTokenCodec(
            @Value("${amansi.referral.token-secret:}") String tokenSecret,
            @Value("${amansi.security.jwt-secret}") String jwtSecret) {
        return new HmacReferralTokenCodec(tokenSecret.isBlank() ? jwtSecret : tokenSecret);
    }
}
