package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverAuthenticationResult;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountNotApprovedException;
import com.amansi.platform.api.AccountRemovedException;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.RateLimiter;
import com.amansi.sharedkernel.RawPassword;
import org.jspecify.annotations.Nullable;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class DriverAuthenticationService {

    private static final Duration PASSWORD_LOGIN_RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW = 5;

    private final OtpService otpService;
    private final TokenService tokenService;
    private final DriverAccountRepository accountRepository;
    private final DriverProfileRepository profileRepository;
    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    public DriverAuthenticationService(
            OtpService otpService, TokenService tokenService,
            DriverAccountRepository accountRepository, DriverProfileRepository profileRepository,
            PasswordEncoder passwordEncoder,
            RateLimiter rateLimiter, Clock clock) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.accountRepository = accountRepository;
        this.profileRepository = profileRepository;
        this.passwordEncoder = passwordEncoder;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber, @Nullable String ipAddress) {
        otpService.requestOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH, ipAddress);
    }

    @Transactional
    public DriverAuthenticationResult verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(DriverAccount.registerViaPhone(phoneNumber, clock.instant())));
        rejectIfRemoved(account);

        if (account.status() == DriverAccountStatus.APPROVED) {
            return new DriverAuthenticated(tokenService.issueTokenPair(account.id(), ActorType.DRIVER));
        }

        String statusToken = tokenService.issueAccessToken(
            account.id(), ActorType.DRIVER, TokenPurpose.ONBOARDING, Duration.ofHours(24));
        return new DriverStatusPending(
            statusToken, account.status(), hasApplied(account), account.statusReason(), account.canResubmit());
    }

    public DriverStatusView statusOf(UUID accountId) {
        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        return new DriverStatusView(account.status(), account.statusReason(), account.canResubmit());
    }

    public TokenPair refresh(String refreshToken) {
        var newPair = tokenService.rotateRefreshToken(refreshToken, ActorType.DRIVER);

        var authenticated = tokenService.validateAccessToken(newPair.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId())
            .orElseThrow(() -> new AccountNotFoundException(authenticated.accountId().toString()));

        if (account.status() != DriverAccountStatus.APPROVED) {
            throw new AccountNotApprovedException("driver account is no longer approved");
        }

        return newPair;
    }

    private boolean hasApplied(DriverAccount account) {
        return account.status() != DriverAccountStatus.PENDING_APPROVAL
            || profileRepository.findByAccountId(account.id()).filter(DriverProfile::submitted).isPresent();
    }

    private static void rejectIfRemoved(DriverAccount account) {
        if (account.isRemoved()) {
            throw new AccountRemovedException("this driver account has been removed");
        }
    }

    @Transactional
    public void setPassword(UUID accountId, String rawPassword) {
        var password = RawPassword.of(rawPassword);

        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        account.setPasswordHash(passwordEncoder.encode(password.value()));
        accountRepository.save(account);
    }

    @Transactional
    public DriverAuthenticationResult loginWithPassword(PhoneNumber phoneNumber, String rawPassword) {
        String rateLimitKey = "driver-password-login-rate:%s".formatted(phoneNumber.value());
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW, PASSWORD_LOGIN_RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many login attempts for this phone number, try again later");
        }

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseThrow(() -> new InvalidCredentialsException("incorrect phone number or password"));

        if (account.passwordHash() == null || !passwordEncoder.matches(rawPassword, account.passwordHash())) {
            throw new InvalidCredentialsException("incorrect phone number or password");
        }
        rejectIfRemoved(account);

        if (account.status() == DriverAccountStatus.APPROVED) {
            return new DriverAuthenticated(tokenService.issueTokenPair(account.id(), ActorType.DRIVER));
        }

        String statusToken = tokenService.issueAccessToken(
            account.id(), ActorType.DRIVER, TokenPurpose.ONBOARDING, Duration.ofHours(24));
        return new DriverStatusPending(
            statusToken, account.status(), hasApplied(account), account.statusReason(), account.canResubmit());
    }
}
