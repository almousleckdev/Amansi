package com.amansi.identityinfrastructure.application;

import com.amansi.platform.api.InvalidCredentialsException;
import com.github.tomakehurst.wiremock.junit5.WireMockExtension;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.RegisterExtension;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Date;
import java.util.List;

import static com.github.tomakehurst.wiremock.client.WireMock.*;
import static com.github.tomakehurst.wiremock.core.WireMockConfiguration.wireMockConfig;
import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class GoogleIdTokenVerifierIntegrationTests {

    @Container
    static PostgreSQLContainer<?> postgres = new PostgreSQLContainer<>(DockerImageName.parse("postgis/postgis:18-3.6-alpine").asCompatibleSubstituteFor("postgres"))
        .withUsername("postgres")
        .withPassword("postgres")
        .withDatabaseName("amansi")
        .withInitScript("db-init/roles.sql");

    @RegisterExtension
    static WireMockExtension wireMock = WireMockExtension.newInstance().options(wireMockConfig().dynamicPort()).build();

    static final RSAKey rsaKey = generateRsaKey();

    private static RSAKey generateRsaKey() {
        try {
            return new RSAKeyGenerator(2048).keyID("test-key").generate();
        } catch (JOSEException e) {
            throw new RuntimeException(e);
        }
    }

    @DynamicPropertySource
    static void properties(DynamicPropertyRegistry registry) throws Exception {
        registry.add("spring.datasource.url", postgres::getJdbcUrl);
        registry.add("spring.datasource.username", () -> "amansi_app");
        registry.add("spring.datasource.password", () -> "amansi_app");
        registry.add("spring.flyway.url", postgres::getJdbcUrl);
        registry.add("spring.flyway.user", () -> "postgres");
        registry.add("spring.flyway.password", () -> "postgres");
        registry.add("amansi.identity.google.jwks-uri", () -> wireMock.baseUrl() + "/certs");
        registry.add("amansi.identity.google.client-id", () -> "test-client-id");
    }

    @BeforeEach
    void stubJwks() {
        wireMock.stubFor(get("/certs").willReturn(okJson(
            "{\"keys\":[" + rsaKey.toPublicJWK().toJSONString() + "]}")));
    }

    @Autowired
    GoogleIdTokenVerifier verifier;

    private String signedToken(String issuer, String audience, Date expiration) throws Exception {
        var claims = new JWTClaimsSet.Builder()
            .subject("google-subject-123")
            .issuer(issuer)
            .audience(audience)
            .expirationTime(expiration)
            .build();
        var jwt = new SignedJWT(new JWSHeader.Builder(JWSAlgorithm.RS256).keyID(rsaKey.getKeyID()).build(), claims);
        jwt.sign(new RSASSASigner(rsaKey));
        return jwt.serialize();
    }

    @Test
    void aValidTokenReturnsTheSubject() throws Exception {
        String token = signedToken("https://accounts.google.com", "test-client-id", Date.from(Instant.now().plusSeconds(300)));

        String subject = verifier.verify(token);

        assertThat(subject).isEqualTo("google-subject-123");
    }

    @Test
    void wrongAudienceThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://accounts.google.com", "wrong-client-id", Date.from(Instant.now().plusSeconds(300)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void wrongIssuerThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://evil.example.com", "test-client-id", Date.from(Instant.now().plusSeconds(300)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void expiredTokenThrowsInvalidCredentials() throws Exception {
        String token = signedToken("https://accounts.google.com", "test-client-id", Date.from(Instant.now().minusSeconds(10)));

        assertThatThrownBy(() -> verifier.verify(token)).isInstanceOf(InvalidCredentialsException.class);
    }
}
