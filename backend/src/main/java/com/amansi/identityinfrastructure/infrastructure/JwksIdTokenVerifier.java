package com.amansi.identityinfrastructure.infrastructure;

import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.jwk.source.JWKSource;
import com.nimbusds.jose.jwk.source.RemoteJWKSet;
import com.nimbusds.jose.proc.BadJOSEException;
import com.nimbusds.jose.proc.JWSVerificationKeySelector;
import com.nimbusds.jose.proc.SecurityContext;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.proc.DefaultJWTProcessor;

import java.net.MalformedURLException;
import java.net.URL;
import java.text.ParseException;
import java.util.Date;

public class JwksIdTokenVerifier {

    private final DefaultJWTProcessor<SecurityContext> processor;
    private final String expectedIssuer;

    public JwksIdTokenVerifier(String jwksUri, String expectedIssuer) {
        this.expectedIssuer = expectedIssuer;
        try {
            JWKSource<SecurityContext> keySource = new RemoteJWKSet<>(new URL(jwksUri));
            var keySelector = new JWSVerificationKeySelector<>(JWSAlgorithm.RS256, keySource);
            this.processor = new DefaultJWTProcessor<>();
            this.processor.setJWSKeySelector(keySelector);
        } catch (MalformedURLException e) {
            throw new IllegalStateException("invalid JWKS URI: " + jwksUri, e);
        }
    }

    public String verifySubjectAndAudience(String idToken, String expectedAudience) {
        try {
            JWTClaimsSet claims = processor.process(idToken, null);

            if (!expectedIssuer.equals(claims.getIssuer())) {
                throw new VerificationFailedException("unexpected issuer: " + claims.getIssuer());
            }
            if (!claims.getAudience().contains(expectedAudience)) {
                throw new VerificationFailedException("unexpected audience");
            }
            if (claims.getExpirationTime() == null || claims.getExpirationTime().before(new Date())) {
                throw new VerificationFailedException("token expired");
            }

            return claims.getSubject();
        } catch (ParseException | BadJOSEException | JOSEException e) {
            throw new VerificationFailedException("token verification failed", e);
        }
    }

    public static class VerificationFailedException extends RuntimeException {
        public VerificationFailedException(String message) {
            super(message);
        }

        public VerificationFailedException(String message, Throwable cause) {
            super(message, cause);
        }
    }
}
