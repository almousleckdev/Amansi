package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountNotApprovedException;
import com.amansi.platform.api.AccountRemovedException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.sharedkernel.PhoneNumber;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.data.redis.core.RedisTemplate;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.testcontainers.containers.GenericContainer;
import org.testcontainers.containers.PostgreSQLContainer;
import org.testcontainers.junit.jupiter.Container;
import org.testcontainers.junit.jupiter.Testcontainers;
import org.testcontainers.utility.DockerImageName;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

@Testcontainers
@SpringBootTest
class DriverAuthenticationServiceIntegrationTests {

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
    DriverAuthenticationService service;

    @Autowired
    DriverAccountRepository accountRepository;

    @Autowired
    TokenService tokenService;

    @Autowired
    RedisTemplate<String, String> redisTemplate;

    private String currentOtpCode(String phone) {
        return redisTemplate.<String, String>opsForHash().get("otp:DRIVER_PHONE_AUTH:%s".formatted(phone), "code");
    }

    @Test
    void aNewDriverPhoneAuthenticationReturnsAStatusPendingResultNotAFullToken() {
        var phone = PhoneNumber.of("+22374000001");
        service.requestPhoneOtp(phone);

        var result = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000001"));

        assertThat(result).isInstanceOf(DriverStatusPending.class);
        assertThat(((DriverStatusPending) result).status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
    }

    @Test
    void anApprovedDriverReceivesAFullTokenPair() {
        var phone = PhoneNumber.of("+22374000002");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000002"));

        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000002"));

        assertThat(result).isInstanceOf(DriverAuthenticated.class);
    }

    @Test
    void statusOfReturnsTheCurrentStatus() {
        var phone = PhoneNumber.of("+22374000003");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000003"));
        var accountId = accountRepository.findByPhoneNumber(phone).orElseThrow().id();

        var status = service.statusOf(accountId);

        assertThat(status.status()).isEqualTo(DriverAccountStatus.PENDING_APPROVAL);
        assertThat(status.statusReason()).isNull();
    }

    @Test
    void refreshingADriverTokenPairIssuesANewOne() {
        var phone = PhoneNumber.of("+22374000004");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000004"));
        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = (DriverAuthenticated) service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000004"));

        var refreshed = service.refresh(result.tokenPair().refreshToken());

        var authenticated = tokenService.validateAccessToken(refreshed.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        assertThat(authenticated.accountId()).isEqualTo(account.id());
    }

    @Test
    void refreshingASuspendedDriverAccountsTokenIsRejected() {
        var phone = PhoneNumber.of("+22374000005");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000005"));
        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = (DriverAuthenticated) service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000005"));
        var refreshToken = result.tokenPair().refreshToken();

        account.suspend("Reason");
        accountRepository.save(account);

        assertThatThrownBy(() -> service.refresh(refreshToken))
            .isInstanceOf(AccountNotApprovedException.class);
    }

    @Test
    void aDeletedDriverCannotSignInOrReRegisterWithTheSamePhoneNumber() {
        var phone = PhoneNumber.of("+22374000020");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000020"));
        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        account.delete("Fraud.");
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        assertThatThrownBy(() -> service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000020")))
            .isInstanceOf(AccountRemovedException.class);
        assertThat(accountRepository.findByPhoneNumber(phone)).isPresent();
    }

    @Test
    void aDeactivatedDriverGetsAStatusTokenInsteadOfSessionTokens() {
        var phone = PhoneNumber.of("+22374000021");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000021"));
        var account = accountRepository.findByPhoneNumber(phone).orElseThrow();
        account.approve();
        account.deactivate("Left the platform.");
        accountRepository.save(account);

        service.requestPhoneOtp(phone);
        var result = service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000021"));

        assertThat(result).isInstanceOf(DriverStatusPending.class);
        var pending = (DriverStatusPending) result;
        assertThat(pending.status()).isEqualTo(DriverAccountStatus.DEACTIVATED);
        assertThat(pending.statusReason()).isEqualTo("Left the platform.");
    }

    @Test
    void settingAPasswordThenLoggingInWithItIssuesAResult() {
        var phone = PhoneNumber.of("+22374000006");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000006"));
        var accountId = accountRepository.findByPhoneNumber(phone).orElseThrow().id();

        service.setPassword(accountId, "a-strong-password");
        var loginResult = service.loginWithPassword(phone, "a-strong-password");

        assertThat(loginResult).isInstanceOf(DriverStatusPending.class);
    }

    @Test
    void loggingInWithTheWrongPasswordIsRejected() {
        var phone = PhoneNumber.of("+22374000007");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000007"));
        var accountId = accountRepository.findByPhoneNumber(phone).orElseThrow().id();
        service.setPassword(accountId, "a-strong-password");

        assertThatThrownBy(() -> service.loginWithPassword(phone, "the-wrong-password"))
            .isInstanceOf(InvalidCredentialsException.class);
    }

    @Test
    void settingATooShortPasswordIsRejected() {
        var phone = PhoneNumber.of("+22374000008");
        service.requestPhoneOtp(phone);
        service.verifyPhoneOtpAndAuthenticate(phone, currentOtpCode("+22374000008"));
        var accountId = accountRepository.findByPhoneNumber(phone).orElseThrow().id();

        assertThatThrownBy(() -> service.setPassword(accountId, "short"))
            .isInstanceOf(IllegalArgumentException.class);
    }
}
