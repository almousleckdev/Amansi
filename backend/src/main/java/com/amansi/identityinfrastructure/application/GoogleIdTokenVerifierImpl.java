package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.infrastructure.VerificationFailedException;
import com.amansi.identityinfrastructure.infrastructure.JwksIdTokenVerifier;
import com.amansi.platform.api.InvalidCredentialsException;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

@Service
class GoogleIdTokenVerifierImpl implements GoogleIdTokenVerifier {

    private final JwksIdTokenVerifier delegate;
    private final String clientId;

    GoogleIdTokenVerifierImpl(
            @Value("${amansi.identity.google.jwks-uri}") String jwksUri,
            @Value("${amansi.identity.google.issuer}") String issuer,
            @Value("${amansi.identity.google.client-id}") String clientId) {
        this.delegate = new JwksIdTokenVerifier(jwksUri, issuer);
        this.clientId = clientId;
    }

    @Override
    public String verify(String idToken) {
        if (clientId == null || clientId.isBlank()) {
            throw new IllegalStateException("Google OAuth client ID is not configured");
        }
        try {
            return delegate.verifySubjectAndAudience(idToken, clientId);
        } catch (VerificationFailedException e) {
            throw new InvalidCredentialsException("invalid Google ID token");
        }
    }
}
