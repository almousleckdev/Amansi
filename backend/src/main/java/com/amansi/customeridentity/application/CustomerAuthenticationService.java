package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.AuthenticatedResult;
import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.OAuthAuthenticationResult;
import com.amansi.customeridentity.domain.PhoneVerificationRequiredResult;
import com.amansi.identityinfrastructure.application.AppleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.GoogleIdTokenVerifier;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountBlockedException;
import com.amansi.platform.api.AccountDeletedException;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.PasswordNotSetException;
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
import java.util.Map;
import java.util.UUID;

@Service
public class CustomerAuthenticationService {

    private static final Duration PASSWORD_LOGIN_RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW = 5;

    private final OtpService otpService;
    private final TokenService tokenService;
    private final GoogleIdTokenVerifier googleIdTokenVerifier;
    private final AppleIdTokenVerifier appleIdTokenVerifier;
    private final CustomerAccountRepository accountRepository;
    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;
    private final Clock clock;

    public CustomerAuthenticationService(
            OtpService otpService, TokenService tokenService,
            GoogleIdTokenVerifier googleIdTokenVerifier, AppleIdTokenVerifier appleIdTokenVerifier,
            CustomerAccountRepository accountRepository, PasswordEncoder passwordEncoder,
            RateLimiter rateLimiter, Clock clock) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.googleIdTokenVerifier = googleIdTokenVerifier;
        this.appleIdTokenVerifier = appleIdTokenVerifier;
        this.accountRepository = accountRepository;
        this.passwordEncoder = passwordEncoder;
        this.rateLimiter = rateLimiter;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public void requestPhoneOtp(PhoneNumber phoneNumber, @Nullable String ipAddress) {
        accountRepository.findByPhoneNumber(phoneNumber).ifPresent(CustomerAuthenticationService::requireSignInAllowed);
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH, ipAddress);
    }

    @Transactional
    public TokenPair verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH, code);

        var existing = accountRepository.findByPhoneNumber(phoneNumber);
        existing.ifPresent(CustomerAuthenticationService::requireSignInAllowed);
        var account = existing
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaPhone(phoneNumber, clock.instant())));

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithGoogle(String idToken) {
        String subject = googleIdTokenVerifier.verify(idToken);
        var existing = accountRepository.findByGoogleSubject(subject);
        existing.ifPresent(CustomerAuthenticationService::requireSignInAllowed);
        var account = existing
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaGoogle(subject, clock.instant())));

        return resultFor(account);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithApple(String idToken) {
        String subject = appleIdTokenVerifier.verify(idToken);
        var existing = accountRepository.findByAppleSubject(subject);
        existing.ifPresent(CustomerAuthenticationService::requireSignInAllowed);
        var account = existing
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaApple(subject, clock.instant())));

        return resultFor(account);
    }

    private static void requireSignInAllowed(CustomerAccount account) {
        switch (account.status()) {
            case ACTIVE -> {
            }
            case BLOCKED -> throw new AccountBlockedException("Your account has been blocked. Contact support.");
            case DELETED -> throw new AccountDeletedException("This account has been deleted. Contact support.");
        }
    }

    private CustomerAccount findAccount(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
    }

    private OAuthAuthenticationResult resultFor(CustomerAccount account) {
        if (account.phoneVerified()) {
            return new AuthenticatedResult(tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER));
        }
        String verificationToken = tokenService.issueAccessToken(
            account.id(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION, Duration.ofMinutes(10));
        return new PhoneVerificationRequiredResult(verificationToken);
    }

    @Transactional(readOnly = true)
    public void requestLinkPhoneOtp(UUID accountId, PhoneNumber phoneNumber) {
        requireSignInAllowed(findAccount(accountId));
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE);
    }

    @Transactional
    public TokenPair completePhoneLinkAndAuthenticate(UUID accountId, PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE, code);

        var account = findAccount(accountId);
        requireSignInAllowed(account);
        var owner = accountRepository.findByPhoneNumber(phoneNumber)
            .filter(found -> !found.id().equals(account.id()));
        if (owner.isPresent()) {
            return joinExistingAccount(account, owner.get());
        }
        account.verifyPhone(phoneNumber);
        accountRepository.save(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    private TokenPair joinExistingAccount(CustomerAccount pending, CustomerAccount owner) {
        if (pending.phoneVerified()) {
            throw new ConflictException("this phone number belongs to another account", "PHONE_ALREADY_USED", Map.of());
        }
        requireSignInAllowed(owner);
        owner.absorbSocialIdentityOf(pending);
        accountRepository.remove(pending);
        accountRepository.save(owner);
        return tokenService.issueTokenPair(owner.id(), ActorType.CUSTOMER);
    }

    @Transactional(readOnly = true)
    public TokenPair refresh(String refreshToken) {
        var tokenPair = tokenService.rotateRefreshToken(refreshToken, ActorType.CUSTOMER);
        var accountId = tokenService.validateAccessToken(tokenPair.accessToken(), ActorType.CUSTOMER, TokenPurpose.ACCESS).accountId();
        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new InvalidCredentialsException("invalid or expired refresh token"));
        requireSignInAllowed(account);
        return tokenPair;
    }

    @Transactional
    public void setPassword(UUID accountId, String rawPassword) {
        var password = RawPassword.of(rawPassword);

        var account = findAccount(accountId);
        requireSignInAllowed(account);
        account.setPasswordHash(passwordEncoder.encode(password.value()));
        accountRepository.save(account);
    }

    @Transactional
    public void changePassword(UUID accountId, String currentPassword, String newPassword) {
        var password = RawPassword.of(newPassword);
        String rateLimitKey = "password-change-rate:%s".formatted(accountId);
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW, PASSWORD_LOGIN_RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many password change attempts, try again later");
        }

        var account = findAccount(accountId);
        requireSignInAllowed(account);
        if (!account.hasPassword()) {
            throw new PasswordNotSetException("PASSWORD_NOT_SET");
        }
        if (!passwordEncoder.matches(currentPassword, account.passwordHash())) {
            throw new InvalidCredentialsException("current password is incorrect");
        }
        account.setPasswordHash(passwordEncoder.encode(password.value()));
        accountRepository.save(account);
    }

    @Transactional
    public TokenPair authenticateWithPassword(PhoneNumber phoneNumber, String rawPassword) {
        String rateLimitKey = "password-login-rate:%s".formatted(phoneNumber.value());
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_PASSWORD_LOGIN_ATTEMPTS_PER_WINDOW, PASSWORD_LOGIN_RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many login attempts for this phone number, try again later");
        }

        var account = accountRepository.findByPhoneNumber(phoneNumber).orElse(null);
        if (account == null) {
            throw new AccountNotFoundException("ACCOUNT_NOT_FOUND");
        }
        if (!account.hasPassword()) {
            throw new PasswordNotSetException("PASSWORD_NOT_SET");
        }
        if (!passwordEncoder.matches(rawPassword, account.passwordHash())) {
            throw new InvalidCredentialsException("incorrect phone number or password");
        }
        requireSignInAllowed(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }
}
