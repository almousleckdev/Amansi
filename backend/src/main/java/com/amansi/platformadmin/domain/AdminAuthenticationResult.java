package com.amansi.platformadmin.domain;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record AdminAuthenticationResult(TokenPair tokenPair, boolean mustChangePassword) {
}
