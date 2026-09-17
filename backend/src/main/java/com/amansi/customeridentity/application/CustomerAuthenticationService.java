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
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.UUID;

@Service
public class CustomerAuthenticationService {

    private final OtpService otpService;
    private final TokenService tokenService;
    private final GoogleIdTokenVerifier googleIdTokenVerifier;
    private final AppleIdTokenVerifier appleIdTokenVerifier;
    private final CustomerAccountRepository accountRepository;

    public CustomerAuthenticationService(OtpService otpService, TokenService tokenService,
            GoogleIdTokenVerifier googleIdTokenVerifier, AppleIdTokenVerifier appleIdTokenVerifier,
            CustomerAccountRepository accountRepository) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.googleIdTokenVerifier = googleIdTokenVerifier;
        this.appleIdTokenVerifier = appleIdTokenVerifier;
        this.accountRepository = accountRepository;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH);
    }

    @Transactional
    public TokenPair verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.CUSTOMER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaPhone(phoneNumber)));

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithGoogle(String idToken) {
        String subject = googleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByGoogleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaGoogle(subject)));

        return resultFor(account);
    }

    @Transactional
    public OAuthAuthenticationResult authenticateWithApple(String idToken) {
        String subject = appleIdTokenVerifier.verify(idToken);
        var account = accountRepository.findByAppleSubject(subject)
            .orElseGet(() -> accountRepository.save(CustomerAccount.registerViaApple(subject)));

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
            .orElseThrow(() -> new IllegalStateException("account not found for verified phone-verification token"));
        account.verifyPhone(phoneNumber);
        accountRepository.save(account);

        return tokenService.issueTokenPair(account.id(), ActorType.CUSTOMER);
    }

    public TokenPair refresh(String refreshToken) {
        return tokenService.rotateRefreshToken(refreshToken, ActorType.CUSTOMER);
    }
}
