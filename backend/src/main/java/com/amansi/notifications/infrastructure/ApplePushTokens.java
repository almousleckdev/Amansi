package com.amansi.notifications.infrastructure;

import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.ECDSASigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.jspecify.annotations.Nullable;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;

class ApplePushTokens {

    private static final Duration LIFETIME = Duration.ofMinutes(40);

    private final ApplePushSettings settings;
    private final Clock clock;
    private @Nullable String token;
    private Instant renewAt = Instant.MIN;

    ApplePushTokens(ApplePushSettings settings, Clock clock) {
        this.settings = settings;
        this.clock = clock;
    }

    synchronized String current() {
        var now = clock.instant();
        if (token == null || !now.isBefore(renewAt)) {
            token = sign(now);
            renewAt = now.plus(LIFETIME);
        }
        return token;
    }

    synchronized void forget(String expired) {
        if (expired.equals(token)) {
            token = null;
        }
    }

    private String sign(Instant now) {
        var jwt = new SignedJWT(
            new JWSHeader.Builder(JWSAlgorithm.ES256).keyID(settings.keyId()).build(),
            new JWTClaimsSet.Builder().issuer(settings.teamId()).issueTime(Date.from(now)).build());
        try {
            jwt.sign(new ECDSASigner(settings.key()));
        } catch (JOSEException exception) {
            throw new IllegalStateException("an Apple push token could not be signed", exception);
        }
        return jwt.serialize();
    }
}
