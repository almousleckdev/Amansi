package com.amansi.driveridentity.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record DriverAuthenticated(TokenPair tokenPair) implements DriverAuthenticationResult {
}
