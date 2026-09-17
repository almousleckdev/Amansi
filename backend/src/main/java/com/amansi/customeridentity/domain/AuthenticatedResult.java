package com.amansi.customeridentity.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record AuthenticatedResult(TokenPair tokenPair) implements OAuthAuthenticationResult {
}
