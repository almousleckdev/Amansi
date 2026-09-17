package com.amansi.identityinfrastructure.application;

import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.InvalidCredentialsException;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Duration;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class TokenServiceIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @Container
    static GenericContainer<?> redis = new GenericContainer<>(DockerImageName.parse("redis:7-alpine"))
        .withExposedPorts(6379);

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("spring.data.redis.host", redis::getHost);
        registry.add("spring.data.redis.port", () -> redis.getMappedPort(6379));
    }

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
        String token = tokenService.issueAccessToken(UUID.randomUUID(), ActorType.CUSTOMER, TokenPurpose.STATUS_CHECK, Duration.ofMinutes(15));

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
