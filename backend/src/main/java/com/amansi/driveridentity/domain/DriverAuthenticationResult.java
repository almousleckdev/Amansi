package com.amansi.driveridentity.domain;

public sealed interface DriverAuthenticationResult permits DriverAuthenticated, DriverStatusPending {
}
