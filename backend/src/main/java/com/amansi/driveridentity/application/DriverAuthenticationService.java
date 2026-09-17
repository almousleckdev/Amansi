package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAuthenticated;
import com.amansi.driveridentity.domain.DriverAuthenticationResult;
import com.amansi.driveridentity.domain.DriverStatusPending;
import com.amansi.identityinfrastructure.application.OtpService;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.identityinfrastructure.domain.OtpPurpose;
import com.amansi.identityinfrastructure.domain.TokenPair;
import com.amansi.identityinfrastructure.domain.TokenPurpose;
import com.amansi.platform.api.AccountNotApprovedException;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.util.UUID;

@Service
public class DriverAuthenticationService {

    private final OtpService otpService;
    private final TokenService tokenService;
    private final DriverAccountRepository accountRepository;

    public DriverAuthenticationService(OtpService otpService, TokenService tokenService,
            DriverAccountRepository accountRepository) {
        this.otpService = otpService;
        this.tokenService = tokenService;
        this.accountRepository = accountRepository;
    }

    public void requestPhoneOtp(PhoneNumber phoneNumber) {
        otpService.requestOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH);
    }

    @Transactional
    public DriverAuthenticationResult verifyPhoneOtpAndAuthenticate(PhoneNumber phoneNumber, String code) {
        otpService.verifyOtp(phoneNumber, OtpPurpose.DRIVER_PHONE_AUTH, code);

        var account = accountRepository.findByPhoneNumber(phoneNumber)
            .orElseGet(() -> accountRepository.save(DriverAccount.registerViaPhone(phoneNumber)));

        if (account.status() == DriverAccountStatus.APPROVED) {
            return new DriverAuthenticated(tokenService.issueTokenPair(account.id(), ActorType.DRIVER));
        }

        String statusToken = tokenService.issueAccessToken(
            account.id(), ActorType.DRIVER, TokenPurpose.STATUS_CHECK, Duration.ofMinutes(10));
        return new DriverStatusPending(statusToken, account.status());
    }

    public DriverAccountStatus checkStatus(UUID accountId) {
        return accountRepository.findById(accountId)
            .orElseThrow(() -> new IllegalStateException("account not found for a validated status-check token"))
            .status();
    }

    public TokenPair refresh(String refreshToken) {
        var newPair = tokenService.rotateRefreshToken(refreshToken, ActorType.DRIVER);

        var authenticated = tokenService.validateAccessToken(newPair.accessToken(), ActorType.DRIVER, TokenPurpose.ACCESS);
        var account = accountRepository.findById(authenticated.accountId())
            .orElseThrow(() -> new IllegalStateException("account not found for a validated refresh token"));

        if (account.status() != DriverAccountStatus.APPROVED) {
            throw new AccountNotApprovedException("driver account is no longer approved");
        }

        return newPair;
    }
}
