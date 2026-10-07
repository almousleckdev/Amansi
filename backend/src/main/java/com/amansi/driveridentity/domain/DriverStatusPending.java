package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public record DriverStatusPending(
    String statusToken, DriverAccountStatus status, boolean onboardingCompleted, @Nullable String statusReason,
    boolean canResubmit) implements DriverAuthenticationResult {
}
