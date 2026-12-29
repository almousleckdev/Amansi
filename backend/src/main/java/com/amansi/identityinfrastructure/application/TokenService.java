package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.SessionId;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AmansiSecurityProperties;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.SessionReplacedException;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.jspecify.annotations.Nullable;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.text.ParseException;
import java.time.Duration;
import java.time.Instant;
import java.util.Arrays;
import java.util.Base64;
import java.util.Date;
import java.util.HexFormat;
import java.util.Optional;
import java.util.UUID;

@Service
public class TokenService {

    private static final Duration ACCESS_TOKEN_TTL = Duration.ofHours(24);
    private static final Duration REFRESH_TOKEN_TTL = Duration.ofDays(30);
    private static final String SESSION_CLAIM = "sid";
    private static final char REFRESH_VALUE_SEPARATOR = '|';

    private final RedisTemplate<String, String> redisTemplate;
    private final byte[] signingSecret;
    private final SecureRandom random = new SecureRandom();

    public TokenService(RedisTemplate<String, String> redisTemplate, AmansiSecurityProperties properties) {
        this.redisTemplate = redisTemplate;
        this.signingSecret = properties.jwtSecret().getBytes(StandardCharsets.UTF_8);
    }

    public String issueAccessToken(UUID accountId, ActorType actorType, TokenPurpose purpose, Duration ttl) {
        var sessionId = purpose == TokenPurpose.ACCESS ? openSession(accountId, actorType, SessionSlot.MAIN) : null;
        return sign(accountId, actorType, purpose, ttl, sessionId);
    }

    public TokenPair issueTokenPair(UUID accountId, ActorType actorType) {
        return issueTokenPair(accountId, actorType, SessionSlot.MAIN);
    }

    public TokenPair issueTokenPair(UUID accountId, ActorType actorType, SessionSlot slot) {
        var sessionId = openSession(accountId, actorType, slot);
        var accessToken = sign(accountId, actorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL, sessionId);
        return new TokenPair(accessToken, storeNewRefreshToken(accountId, actorType, sessionId));
    }

    public void revokeSessions(UUID accountId, ActorType actorType) {
        redisTemplate.delete(Arrays.stream(SessionSlot.values())
            .map(slot -> sessionKey(accountId, actorType, slot)).toList());
    }

    public void revokeSession(AuthenticatedToken actor) {
        redisTemplate.delete(sessionKey(actor.accountId(), actor.actorType(), actor.slot()));
    }

    public void revokeOtherSessions(AuthenticatedToken actor) {
        redisTemplate.delete(Arrays.stream(SessionSlot.values())
            .filter(slot -> slot != actor.slot())
            .map(slot -> sessionKey(actor.accountId(), actor.actorType(), slot)).toList());
    }

    public AuthenticatedToken validateAccessToken(String token, ActorType expectedActorType, TokenPurpose expectedPurpose) {
        try {
            var signedJwt = SignedJWT.parse(token);
            if (!signedJwt.verify(new MACVerifier(signingSecret))) {
                throw new InvalidCredentialsException("invalid token signature");
            }

            var claims = signedJwt.getJWTClaimsSet();
            if (claims.getExpirationTime() == null || claims.getExpirationTime().before(new Date())) {
                throw new InvalidCredentialsException("token expired");
            }

            var actorType = ActorType.valueOf(claims.getStringClaim("actor_type"));
            var purpose = TokenPurpose.valueOf(claims.getStringClaim("token_purpose"));

            if (actorType != expectedActorType || purpose != expectedPurpose) {
                throw new InvalidCredentialsException("token not valid for this operation");
            }

            var accountId = UUID.fromString(claims.getSubject());
            if (purpose != TokenPurpose.ACCESS) {
                return new AuthenticatedToken(accountId, actorType, purpose);
            }
            var session = requireCurrentSession(accountId, actorType, claims.getStringClaim(SESSION_CLAIM));
            return new AuthenticatedToken(accountId, actorType, purpose, session);
        } catch (ParseException | JOSEException | IllegalArgumentException | NullPointerException e) {
            throw new InvalidCredentialsException("malformed token");
        }
    }

    public TokenPair rotateRefreshToken(String refreshToken, ActorType expectedActorType) {
        var stored = redisTemplate.opsForValue().getAndDelete(refreshKey(expectedActorType, refreshToken));
        if (stored == null) {
            throw new InvalidCredentialsException("invalid or expired refresh token");
        }
        var separator = stored.indexOf(REFRESH_VALUE_SEPARATOR);
        if (separator < 0) {
            throw new InvalidCredentialsException("invalid or expired refresh token");
        }
        var accountId = UUID.fromString(stored.substring(0, separator));
        var sessionId = stored.substring(separator + 1);
        var session = requireCurrentSession(accountId, expectedActorType, sessionId);

        redisTemplate.expire(sessionKey(accountId, expectedActorType, session.slot()), REFRESH_TOKEN_TTL);
        var accessToken = sign(accountId, expectedActorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL, sessionId);
        return new TokenPair(accessToken, storeNewRefreshToken(accountId, expectedActorType, sessionId));
    }

    private String sign(
            UUID accountId, ActorType actorType, TokenPurpose purpose, Duration ttl, @Nullable String sessionId) {
        try {
            var claims = new JWTClaimsSet.Builder()
                .subject(accountId.toString())
                .claim("actor_type", actorType.name())
                .claim("token_purpose", purpose.name())
                .jwtID(UUID.randomUUID().toString())
                .issueTime(Date.from(Instant.now()))
                .expirationTime(Date.from(Instant.now().plus(ttl)));
            if (sessionId != null) {
                claims.claim(SESSION_CLAIM, sessionId);
            }

            var signedJwt = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims.build());
            signedJwt.sign(new MACSigner(signingSecret));
            return signedJwt.serialize();
        } catch (JOSEException e) {
            throw new IllegalStateException("failed to sign access token", e);
        }
    }

    private String openSession(UUID accountId, ActorType actorType, SessionSlot slot) {
        if (!slot.isAvailableTo(actorType)) {
            throw new IllegalArgumentException("a %s account has a single session".formatted(actorType));
        }
        var session = SessionId.openIn(slot);
        redisTemplate.opsForValue().set(sessionKey(accountId, actorType, slot), session.value(), REFRESH_TOKEN_TTL);
        return session.value();
    }

    public Optional<String> currentSessionId(UUID accountId, ActorType actorType) {
        return Optional.ofNullable(redisTemplate.opsForValue().get(sessionKey(accountId, actorType, SessionSlot.MAIN)));
    }

    public boolean isCurrentSession(UUID accountId, ActorType actorType, String sessionId) {
        var current = redisTemplate.opsForValue().get(sessionKey(accountId, actorType, SessionId.parse(sessionId).slot()));
        return current != null && MessageDigest.isEqual(
            current.getBytes(StandardCharsets.UTF_8), sessionId.getBytes(StandardCharsets.UTF_8));
    }

    private SessionId requireCurrentSession(UUID accountId, ActorType actorType, @Nullable String presentedSessionId) {
        if (presentedSessionId == null || !isCurrentSession(accountId, actorType, presentedSessionId)) {
            throw new SessionReplacedException();
        }
        return SessionId.parse(presentedSessionId);
    }

    private String storeNewRefreshToken(UUID accountId, ActorType actorType, String sessionId) {
        byte[] randomBytes = new byte[32];
        random.nextBytes(randomBytes);
        String refreshToken = Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes);

        redisTemplate.opsForValue().set(
            refreshKey(actorType, refreshToken), accountId.toString() + REFRESH_VALUE_SEPARATOR + sessionId, REFRESH_TOKEN_TTL);
        return refreshToken;
    }

    private static String sessionKey(UUID accountId, ActorType actorType, SessionSlot slot) {
        var mainKey = "session:%s:%s".formatted(actorType, accountId);
        return slot == SessionSlot.MAIN ? mainKey : "%s:%s".formatted(mainKey, slot);
    }

    private static String refreshKey(ActorType actorType, String refreshToken) {
        return "refresh:%s:%s".formatted(actorType, sha256(refreshToken));
    }

    private static String sha256(String value) {
        try {
            return HexFormat.of().formatHex(
                MessageDigest.getInstance("SHA-256").digest(value.getBytes(StandardCharsets.UTF_8)));
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException("SHA-256 is unavailable", e);
        }
    }
}
