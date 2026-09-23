package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.domain.TokenPair;

public record TokenPairResponse(String accessToken, String refreshToken) {

    public static TokenPairResponse from(TokenPair pair) {
        return new TokenPairResponse(pair.accessToken(), pair.refreshToken());
    }
}
