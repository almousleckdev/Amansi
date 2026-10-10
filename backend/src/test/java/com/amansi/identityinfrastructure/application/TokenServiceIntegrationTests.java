package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.testsupport.PostgresRedisIntegrationTest;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@SpringBootTest
class TokenServiceIntegrationTests extends PostgresRedisIntegrationTest {

    @Autowired
    TokenService tokenService;

    @Test
    void anIssuedAccessTokenValidatesBackToTheSameAccountAndActorType() {
        UUID accountId = UUID.randomUUID();
        String token = tokenService.issueAccessToken(accountId, ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        var authenticated = tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS);

        assertThat(authenticated.accountId()).isEqualTo(accountId);
        assertThat(authenticated.actorType()).isEqualTo(ActorType.CUSTOMER);
        assertThat(authenticated.purpose()).isEqualTo(TokenPurpose.ACCESS);
    }

    @Test
    void validatingWithTheWrongActorTypeThrowsInvalidCredentials() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.DRIVER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void validatingWithTheWrongPurposeThrowsInvalidCredentials() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ONBOARDING, Duration.ofMinutes(15));

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void anExpiredAccessTokenFailsValidation() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMillis(1));

        await(50);

        assertThatThrownBy(() -> tokenService.validateAccessToken(token, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void aTamperedTokenFailsValidation() {
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.ACCESS, Duration.ofMinutes(15));
        String tampered = token.substring(0, token.length() - 4) + "abcd";

        assertThatThrownBy(() -> tokenService.validateAccessToken(tampered, ActorType.CUSTOMER, TokenPurpose.ACCESS))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void rotatingARefreshTokenIssuesANewPairAndInvalidatesTheOldRefreshToken() {
        UUID accountId = UUID.randomUUID();
        var pair = tokenService.issueTokenPair(accountId, ActorType.DRIVER);

        var rotated = tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER);

        var authenticated = tokenService.validateAccessToken(rotated.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(accountId);

        assertThatThrownBy(() -> tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void rotatingWithTheWrongActorTypeThrowsInvalidCredentials() {
        var pair = tokenService.issueTokenPair(UUID.randomUUID(), ActorType.CUSTOMER);

        assertThatThrownBy(() -> tokenService.rotateRefreshToken(pair.refreshToken(), ActorType.DRIVER))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    private static void await(long millis) {
        try {
            Thread.sleep(millis);
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
        }
    }
}
