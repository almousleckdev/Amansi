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
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.InvalidCredentialsException;
import com.amansi.platform.api.PasswordNotSetException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.RateLimiter;
import com.amansi.sharedkernel.RawPassword;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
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

    public void requestPhoneOtp(PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH);
    }

    @Transactional
    public TokenPair verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaPhone(phoneNumber, clock.instant())));

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithGoogle(String idToken) {
        String subject = googleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByGoogleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaGoogle(subject, clock.instant())));

        return resultFor(account);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithApple(String idToken) {
        String subject = appleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByAppleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaApple(subject, clock.instant())));

        return resultFor(account);
    }

    private OAuthAuthenticationResult resultFor(CustomerAccount account) {
        if (account.phoneVerified()) {
            return new AuthenticatedResult(tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER));
        }
        String verificationToken = tokenService.issueAccessToken(
            account.id(), ActorType.CUSTOMER, TokenPurpose.PHONE_VERIFICATION, Duration.ofMinutes(10));
        return new PhoneVerificationRequiredResult(verificationToken);
    }

    public void requestLinkPhoneOtp(UUID accountId, PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE);
    }

    @Transactional
    public TokenPair completePhoneLinkAndAuthenticate(UUID accountId, PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_LINK_PHONE, code);

        var account = accountRepository.findById(accountId)
            .orElseThrow(() -> new AccountNotFoundException(accountId.toString()));
        account.verifyPhone(phoneNumber);
        accountRepository.save(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    public TokenPair refresh(String refreshToken) {
        return tokenService.rotateRefreshToken(refreshToken, ActorType.CUSTOMER);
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

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    @Transactional
    public TokenPair createInitialPassword(PhoneNumber phoneNumber, String rawPassword) {
        var password = RawPassword.of(rawPassword);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseThrow(() -> new AccountNotFoundException(phoneNumber.value()));

        if (account.hasPassword()) {
            throw new DomainException("password already set");
        }

        account.setPasswordHash(passwordEncoder.encode(password.value()));
        accountRepository.save(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }
}
