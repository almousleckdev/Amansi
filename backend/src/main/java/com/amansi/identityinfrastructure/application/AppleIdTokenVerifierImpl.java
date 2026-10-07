package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.infrastructure.VerificationFailedException;
import com.amansi.identityinfrastructure.infrastructure.JwksIdTokenVerifier;
import com.amansi.platform.api.InvalidCredentialsException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
class AppleIdTokenVerifierImpl implements AppleIdTokenVerifier {

    private final JwksIdTokenVerifier delegate;
    private final String clientId;

    AppleIdTokenVerifierImpl(
            @Value("${amansi.identity.apple.jwks-uri}") String jwksUri,
            @Value("${amansi.identity.apple.issuer}") String issuer,
            @Value("${amansi.identity.apple.client-id}") String clientId) {
        this.delegate = new JwksIdTokenVerifier(jwksUri, issuer);
        this.clientId = clientId;
    }

    @Override
    public String verify(String idToken) {
        if (clientId == null || clientId.isBlank()) {
            throw new IllegalStateException("Apple OAuth client ID is not configured");
        }
        try {
            return delegate.verifySubjectAndAudience(idToken, clientId);
        } catch (VerificationFailedException e) {
            throw new InvalidCredentialsException("invalid Apple ID token");
        }
    }
}
