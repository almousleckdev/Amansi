package com.amansi.platformadmin.interfaces;

import com.amansi.platformadmin.domain.AdminAuthenticationResult;

public record AdminAuthenticationResponse(String accessToken, String refreshToken, boolean mustChangePassword) {

    public static AdminAuthenticationResponse from(AdminAuthenticationResult result) {
        return new AdminAuthenticationResponse(result.tokenPair().accessToken(), result.tokenPair().refreshToken(), result.mustChangePassword());
    }
}
