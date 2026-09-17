package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.AuthenticatedToken;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.identityinfrastructure.infrastructure.AmansiSecurityProperties;
import com.amansi.platform.api.InvalidCredentialsException;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.MACSigner;
import com.nimbusds.jose.crypto.MACVerifier;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.stereotype.Service;

import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.text.ParseException;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Date;
import java.util.UUID;

@Service
public class TokenService {

    private static final Duration ACCESS_TOKEN_TTL = Duration.ofMinutes(15);
    private static final Duration REFRESH_TOKEN_TTL = Duration.ofDays(30);

    private final RedisTemplate<String, String> redisTemplate;
    private final byte[] signingSecret;
    private final SecureRandom random = new SecureRandom();

    public TokenService(RedisTemplate<String, String> redisTemplate, AmansiSecurityProperties properties) {
        this.redisTemplate = redisTemplate;
        this.signingSecret = properties.jwtSecret().getBytes(StandardCharsets.UTF_8);
    }

    public String issueAccessToken(UUID accountId, ActorType actorType, TokenPurpose purpose, Duration ttl) {
        try {
            var claims = new JWTClaimsSet.Builder()
                .subject(accountId.toString())
                .claim("actor_type", actorType.name())
                .claim("token_purpose", purpose.name())
                .jwtID(UUID.randomUUID().toString())
                .issueTime(Date.from(Instant.now()))
                .expirationTime(Date.from(Instant.now().plus(ttl)))
                .build();

            var signedJwt = new SignedJWT(new JWSHeader(JWSAlgorithm.HS256), claims);
            signedJwt.sign(new MACSigner(signingSecret));
            return signedJwt.serialize();
        } catch (JOSEException e) {
            throw new IllegalStateException("failed to sign access token", e);
        }
    }

    public TokenPair issueTokenPair(UUID accountId, ActorType actorType) {
        String accessToken = issueAccessToken(accountId, actorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL);
        String refreshToken = storeNewRefreshToken(accountId, actorType);
        return new TokenPair(accessToken, refreshToken);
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

            return new AuthenticatedToken(UUID.fromString(claims.getSubject()), actorType, purpose);
        } catch (ParseException | JOSEException e) {
            throw new InvalidCredentialsException("malformed token");
        }
    }

    public TokenPair rotateRefreshToken(String refreshToken, ActorType expectedActorType) {
        String redisKey = "refresh:%s:%s".formatted(expectedActorType, refreshToken);
        String accountIdValue = redisTemplate.opsForValue().get(redisKey);
        if (accountIdValue == null) {
            throw new InvalidCredentialsException("invalid or expired refresh token");
        }

        redisTemplate.delete(redisKey);

        UUID accountId = UUID.fromString(accountIdValue);
        String accessToken = issueAccessToken(accountId, expectedActorType, TokenPurpose.ACCESS, ACCESS_TOKEN_TTL);
        String newRefreshToken = storeNewRefreshToken(accountId, expectedActorType);
        return new TokenPair(accessToken, newRefreshToken);
    }

    private String storeNewRefreshToken(UUID accountId, ActorType actorType) {
        byte[] randomBytes = new byte[32];
        random.nextBytes(randomBytes);
        String refreshToken = Base64.getUrlEncoder().withoutPadding().encodeToString(randomBytes);

        String redisKey = "refresh:%s:%s".formatted(actorType, refreshToken);
        redisTemplate.opsForValue().set(redisKey, accountId.toString(), REFRESH_TOKEN_TTL);
        return refreshToken;
    }
}
