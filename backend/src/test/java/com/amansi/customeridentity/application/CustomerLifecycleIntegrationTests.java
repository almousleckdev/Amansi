package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.identityinfrastructure.application.AppleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountBlockedException;
import com.amansi.platform.api.AccountDeletedException;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platformadmin.application.AdminActorContext;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.ResolvedAdminActor;
import com.amansi.platformadmin.domain.AuditLogFilter;
import com.amansi.platformadmin.domain.Permission;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class CustomerLifecycleIntegrationTests {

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
    CustomerAdminService adminService;

    @Autowired
    CustomerAuthenticationService authenticationService;

    @Autowired
    CustomerAccountRepository repository;

    @Autowired
    TokenService tokenService;

    @Autowired
    PasswordEncoder passwordEncoder;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    @Autowired
    AuditLogService auditLogService;

    @AfterEach
    void cleanUp() {
        AdminActorContext.clear();
    }

    private void actAs(Permission... permissions) {
        AdminActorContext.set(new ResolvedAdminActor(UUID.randomUUID(), Set.of(permissions)));
    }

    private CustomerAccount phoneAccount(String phone) {
        return repository.save(CustomerAccount.registerViaPhone(PhoneNumber.of(phone), Instant.now()));
    }

    private void block(CustomerAccount account) {
        actAs(Permission.CUSTOMER_BLOCK);
        adminService.block(account.id(), "Fraudulent orders.");
        AdminActorContext.clear();
    }

    private void delete(CustomerAccount account) {
        actAs(Permission.CUSTOMER_DELETE);
        adminService.delete(account.id(), "Confirmed fraud.");
        AdminActorContext.clear();
    }

    private String otpCode(String purpose, String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:%s:%s".formatted(purpose, phone), "code");
    }

    @Test
    void anAdminBlocksAndUnblocksACustomerAndBothAreAudited() {
        var account = phoneAccount("+22377000001");
        actAs(Permission.CUSTOMER_BLOCK, Permission.CUSTOMER_UNBLOCK, Permission.CUSTOMER_READ);

        adminService.block(account.id(), "Fraudulent orders.");
        var blocked = adminService.detail(account.id());
        adminService.unblock(account.id());
        var restored = adminService.detail(account.id());

        assertThat(blocked.status()).isEqualTo(CustomerAccountStatus.BLOCKED);
        assertThat(blocked.statusReason()).isEqualTo("Fraudulent orders.");
        assertThat(restored.status()).isEqualTo(CustomerAccountStatus.ACTIVE);
        assertThat(restored.statusReason()).isNull();

        actAs(Permission.AUDIT_LOG_READ);
        var entries = auditLogService.search(new AuditLogFilter(null, null, "CustomerAccount", null, null, null), 0, 100);
        assertThat(entries.entries())
            .filteredOn(view -> account.id().toString().equals(view.entry().resourceId()))
            .extracting(view -> view.entry().action())
            .contains("CUSTOMER_BLOCKED", "CUSTOMER_UNBLOCKED");
    }

    @Test
    void deletingHidesTheCustomerFromTheDefaultListButShowsItUnderTheDeletedFilter() {
        var account = phoneAccount("+22377000002");
        delete(account);
        actAs(Permission.CUSTOMER_READ);

        var defaultList = adminService.list("77000002", null, null, 0, 20);
        var deletedList = adminService.list("77000002", null, CustomerAccountStatus.DELETED, 0, 20);

        assertThat(defaultList.items()).isEmpty();
        assertThat(deletedList.items()).extracting(item -> item.phoneNumber()).containsExactly("+22377000002");
    }

    @Test
    void blockingRequiresAReasonAndInvalidTransitionsAreClientErrors() {
        var account = phoneAccount("+22377000003");
        actAs(Permission.CUSTOMER_BLOCK, Permission.CUSTOMER_UNBLOCK, Permission.CUSTOMER_DELETE);

        assertThatThrownBy(() -> adminService.block(account.id(), " ")).isInstanceOf(IllegalArgumentException.class);
        assertThatThrownBy(() -> adminService.unblock(account.id())).isInstanceOf(DomainException.class);

        adminService.delete(account.id(), "Confirmed fraud.");
        assertThatThrownBy(() -> adminService.block(account.id(), "Again")).isInstanceOf(DomainException.class);
        assertThatThrownBy(() -> adminService.delete(account.id(), "Again")).isInstanceOf(DomainException.class);
    }

    @Test
    void eachLifecycleActionRequiresItsOwnPermission() {
        var account = phoneAccount("+22377000004");
        actAs(Permission.CUSTOMER_READ);

        assertThatThrownBy(() -> adminService.block(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> adminService.unblock(account.id())).isInstanceOf(AuthorizationDeniedException.class);
        assertThatThrownBy(() -> adminService.delete(account.id(), "Reason")).isInstanceOf(AuthorizationDeniedException.class);
    }

    @Test
    void aBlockedCustomerCannotRequestOrVerifyAnOtp() {
        var phone = PhoneNumber.of("+22377000005");
        authenticationService.requestPhoneOtp(phone);
        var account = repository.save(CustomerAccount.registerViaPhone(phone, Instant.now()));
        var code = otpCode("CUSTOMER_PHONE_AUTH", phone.value());
        block(account);

        assertThatThrownBy(() -> authenticationService.requestPhoneOtp(phone)).isInstanceOf(AccountBlockedException.class);
        assertThatThrownBy(() -> authenticationService.verifyPhoneOtpAndAuthenticate(phone, code))
            .isInstanceOf(AccountBlockedException.class);
    }

    @Test
    void aBlockedCustomerCannotSignInWithAPassword() {
        var account = phoneAccount("+22377000006");
        account.setPasswordHash(passwordEncoder.encode("a-strong-password"));
        repository.save(account);
        block(account);

        assertThatThrownBy(() -> authenticationService.authenticateWithPassword(PhoneNumber.of("+22377000006"), "a-strong-password"))
            .isInstanceOf(AccountBlockedException.class);
    }

    @Test
    void aWrongPasswordOnABlockedAccountDoesNotRevealItsStatus() {
        var account = phoneAccount("+22377000007");
        account.setPasswordHash(passwordEncoder.encode("a-strong-password"));
        repository.save(account);
        block(account);

        assertThatThrownBy(() -> authenticationService.authenticateWithPassword(PhoneNumber.of("+22377000007"), "wrong-password-1"))
            .hasMessageContaining("incorrect");
    }

    @Test
    void aBlockedCustomerCannotRefreshASession() {
        var account = phoneAccount("+22377000008");
        var pair = tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
        block(account);

        assertThatThrownBy(() -> authenticationService.refresh(pair.refreshToken())).isInstanceOf(AccountBlockedException.class);
        assertThatThrownBy(() -> authenticationService.refresh(pair.refreshToken())).isNotInstanceOf(AccountBlockedException.class);
    }

    @Test
    void aBlockedCustomerCannotSetAPasswordOrCreateAnInitialOne() {
        var account = phoneAccount("+22377000009");
        block(account);

        assertThatThrownBy(() -> authenticationService.setPassword(account.id(), "a-strong-password"))
            .isInstanceOf(AccountBlockedException.class);
        assertThatThrownBy(() -> authenticationService.createInitialPassword(PhoneNumber.of("+22377000009"), "a-strong-password"))
            .isInstanceOf(AccountBlockedException.class);
    }

    @Test
    void anUnblockedCustomerCanSignInAgain() {
        var account = phoneAccount("+22377000010");
        account.setPasswordHash(passwordEncoder.encode("a-strong-password"));
        repository.save(account);
        block(account);
        actAs(Permission.CUSTOMER_UNBLOCK);
        adminService.unblock(account.id());
        AdminActorContext.clear();

        var pair = authenticationService.authenticateWithPassword(PhoneNumber.of("+22377000010"), "a-strong-password");

        var authenticated = tokenService.validateAccessToken(pair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(account.id());
    }

    @Test
    void aDeletedCustomerCannotSignInAndTheirPhoneStaysReserved() {
        var phone = PhoneNumber.of("+22377000011");
        var account = phoneAccount("+22377000011");
        account.setPasswordHash(passwordEncoder.encode("a-strong-password"));
        repository.save(account);
        delete(account);

        assertThatThrownBy(() -> authenticationService.authenticateWithPassword(phone, "a-strong-password"))
            .isInstanceOf(AccountDeletedException.class);
        assertThatThrownBy(() -> authenticationService.requestPhoneOtp(phone)).isInstanceOf(AccountDeletedException.class);
        assertThat(repository.findByPhoneNumber(phone)).isPresent();
    }

    @Test
    void aBlockedOrDeletedCustomerCannotSignInWithGoogleOrApple() {
        var googleAccount = repository.save(CustomerAccount.registerViaGoogle("lifecycle-google-sub", Instant.now()));
        var appleAccount = repository.save(CustomerAccount.registerViaApple("lifecycle-apple-sub", Instant.now()));
        block(googleAccount);
        delete(appleAccount);

        assertThatThrownBy(() -> authenticationService.authenticateWithGoogle("test-only-not-a-real-jwt:lifecycle-google-sub"))
            .isInstanceOf(AccountBlockedException.class);
        assertThatThrownBy(() -> authenticationService.authenticateWithApple("test-only-not-a-real-jwt:lifecycle-apple-sub"))
            .isInstanceOf(AccountDeletedException.class);
    }

    @TestConfiguration
    static class FakeVerifierConfig {
        @Bean
        @Primary
        GoogleIdTokenVerifier googleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }

        @Bean
        @Primary
        AppleIdTokenVerifier appleIdTokenVerifier() {
            return idToken -> idToken.replace("test-only-not-a-real-jwt:", "");
        }
    }
}
