package com.amansi.driveridentity.interfaces;

import org.jspecify.annotations.Nullable;

import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverAuthenticationResult;
import com.amansi.driveridentity.domain.DriverStatusPending;

public record DriverAuthenticationResponse(
    boolean approved,
    String accessToken,
    String refreshToken,
    String statusToken,
    String status,
    Boolean onboardingCompleted,
    @Nullable String statusReason,
    boolean canResubmit) {

    public static DriverAuthenticationResponse from(DriverAuthenticationResult result) {
        return switch (result) {
            case DriverAuthenticated authenticated -> new DriverAuthenticationResponse(
                true, authenticated.tokenPair().accessToken(), authenticated.tokenPair().refreshToken(), null, null, true, null,
                false);
            case DriverStatusPending pending -> new DriverAuthenticationResponse(
                false, null, null, pending.statusToken(), pending.status().name(), pending.onboardingCompleted(),
                pending.statusReason(), pending.canResubmit());
        };
    }
}
