package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.domain.AuthenticatedResult;
import com.amansi.customeridentity.domain.OAuthAuthenticationResult;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;

public record OAuthAuthenticationResponse(
    boolean phoneVerificationRequired,
    String accessToken,
    String refreshToken,
    String verificationToken
) {

    public static OAuthAuthenticationResponse from(OAuthAuthenticationResult result) {
        return switch (result) {
            case AuthenticatedResult authenticated -> new OAuthAuthenticationResponse(
                false, authenticated.tokenPair().accessToken(), authenticated.tokenPair().refreshToken(), null);
            case PhoneVerificationRequiredResult pending -> new OAuthAuthenticationResponse(
                true, null, null, pending.verificationToken());
        };
    }
}
