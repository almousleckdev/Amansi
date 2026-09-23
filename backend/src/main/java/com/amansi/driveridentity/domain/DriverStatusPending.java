package com.amansi.driveridentity.domain;

public record DriverStatusPending(String statusToken, DriverAccountStatus status, boolean onboardingCompleted) implements DriverAuthenticationResult {
}
