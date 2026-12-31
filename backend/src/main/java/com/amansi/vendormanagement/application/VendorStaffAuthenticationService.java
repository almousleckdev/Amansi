package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.SessionSlot;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountLockedException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.RateLimiter;
import com.amansi.sharedkernel.RawPassword;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.BusinessStatus;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffAuthenticated;
import com.amansi.vendormanagement.domain.VendorStaffAuthenticationResult;
import com.amansi.vendormanagement.domain.VendorStaffRegistrationPending;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;

@Service
public class VendorStaffAuthenticationService {

    private static final Duration PASSWORD_LOGIN_RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW = 5;

    private final OtpService otpService;
    private final TokenService tokenService;
    private final VendorStaffAccountAuthRepository accountRepository;
    private final UnregisteredVendorAccounts unregisteredAccounts;
    private final BusinessRepository businessRepository;
    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    public VendorStaffAuthenticationService(
            OtpService otpService, TokenService tokenService, VendorStaffAccountAuthRepository accountRepository,
            UnregisteredVendorAccounts unregisteredAccounts, BusinessRepository businessRepository,
            PasswordEncoder passwordEncoder, RateLimiter rateLimiter, Clock clock) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.accountRepository = accountRepository;
        this.unregisteredAccounts = unregisteredAccounts;
        this.businessRepository = businessRepository;
        this.passwordEncoder = passwordEncoder;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber, @Nullable String ipAddress) {
        otpService.requestOtp(phoneNumber, OtpPurpose.VENDOR_STAFF_PHONE_AUTH, ipAddress);
    }

    @Transactional
    public VendorStaffAuthenticationResult verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code, SessionSlot slot) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.VENDOR_STAFF_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> {
                var registered = VendorStaffAccount.registerViaPhone(phoneNumber, clock.instant());
                accountRepository.save(registered);
                return registered;
            });

        return resultFor(account, slot);
    }

    public TokenPair refresh(String refreshToken) {
        var tokenPair = tokenService.rotateRefreshToken(refreshToken, ActorType.VENDOR_STAFF);
        var accountId = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.VENDOR_STAFF, TokenPurpose.ACCESS).accountId();
        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new InvalidCredentialsException("invalid or expired refresh token"));
        requireUsable(account);
        return tokenPair;
    }

    @Transactional
    public void setPassword(UUID accountId, String rawPassword) {
        var password = RawPassword.of(rawPassword);

        var passwordHash = passwordEncoder.encode(password.value());
        unregisteredAccounts.whileLocked(accountId, account -> {
            account.setPasswordHash(passwordHash);
            accountRepository.save(account);
            return account;
        });
    }

    @Transactional
    public VendorStaffAuthenticationResult loginWithPassword(PhoneNumber phoneNumber, String rawPassword, SessionSlot slot) {
        String rateLimitKey = "vendor-staff-password-login-rate:%s".formatted(phoneNumber.value());
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW, PASSWORD_LOGIN_RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many login attempts for this phone number, try again later");
        }

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseThrow(() -> new InvalidCredentialsException("incorrect phone number or password"));

        if (!account.hasPassword() || !passwordEncoder.matches(rawPassword, account.passwordHash())) {
            throw new InvalidCredentialsException("incorrect phone number or password");
        }

        return resultFor(account, slot);
    }

    private void requireUsable(VendorStaffAccount account) {
        if (!account.isActive()) {
            throw new AccountLockedException("this staff account has been deactivated");
        }
        if (account.isLinkedToBusiness() && isBusinessDeleted(account)) {
            throw new AccountLockedException("this business has been removed from Naddina");
        }
    }

    private boolean isBusinessDeleted(VendorStaffAccount account) {
        return businessRepository.findById(account.businessId())
            .map(business -> business.status() == BusinessStatus.DELETED)
            .orElse(false);
    }

    private VendorStaffAuthenticationResult resultFor(VendorStaffAccount account, SessionSlot slot) {
        requireUsable(account);
        if (account.isLinkedToBusiness()) {
            return new VendorStaffAuthenticated(tokenService.issueTokenPair(account.id(), ActorType.VENDOR_STAFF, slot));
        }

        String onboardingToken = tokenService.issueAccessToken(
            account.id(), ActorType.VENDOR_STAFF, TokenPurpose.ONBOARDING, Duration.ofHours(24));
        return new VendorStaffRegistrationPending(onboardingToken, account.id());
    }
}
