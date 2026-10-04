package com.amansi.customeridentity.interfaces;

import com.amansi.customeridentity.application.CustomerAuthenticationService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/customer/auth")
public class CustomerAuthController {

    private final CustomerAuthenticationService service;

    public CustomerAuthController(CustomerAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestOtp(@Valid @RequestBody PhoneOtpRequest request) {
        service.requestPhoneOtp(PhoneNumber.of(request.phoneNumber()));
    }

    @PostMapping("/otp/verify")
    public TokenPairResponse verifyOtp(@Valid @RequestBody OtpVerifyRequest request) {
        var tokenPair = service.verifyPhoneOtpAndAuthenticate(PhoneNumber.of(request.phoneNumber()), request.code());
        return TokenPairResponse.from(tokenPair);
    }

    @PostMapping("/google")
    public OAuthAuthenticationResponse google(@Valid @RequestBody IdTokenRequest request) {
        return OAuthAuthenticationResponse.from(service.authenticateWithGoogle(request.idToken()));
    }

    @PostMapping("/apple")
    public OAuthAuthenticationResponse apple(@Valid @RequestBody IdTokenRequest request) {
        return OAuthAuthenticationResponse.from(service.authenticateWithApple(request.idToken()));
    }

    @PostMapping("/verify-phone/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestLinkPhoneOtp(@Valid @RequestBody PhoneOtpRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.requestLinkPhoneOtp(accountId, PhoneNumber.of(request.phoneNumber()));
    }

    @PostMapping("/verify-phone/otp/verify")
    public TokenPairResponse completePhoneLink(@Valid @RequestBody OtpVerifyRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        var tokenPair = service.completePhoneLinkAndAuthenticate(accountId, PhoneNumber.of(request.phoneNumber()), request.code());
        return TokenPairResponse.from(tokenPair);
    }

    @PostMapping("/refresh")
    public TokenPairResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return TokenPairResponse.from(service.refresh(request.refreshToken()));
    }

    @PostMapping("/password/login")
    public TokenPairResponse passwordLogin(@Valid @RequestBody PasswordLoginRequest request) {
        var tokenPair = service.authenticateWithPassword(PhoneNumber.of(request.phoneNumber()), request.password());
        return TokenPairResponse.from(tokenPair);
    }

    @PostMapping("/password/set")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void setPassword(@Valid @RequestBody SetPasswordRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.setPassword(accountId, request.password());
    }

    @PostMapping("/password/change")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changePassword(@Valid @RequestBody ChangePasswordRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.changePassword(accountId, request.currentPassword(), request.newPassword());
    }

    @PostMapping("/password/create-initial")
    public TokenPairResponse createInitialPassword(@Valid @RequestBody InitialPasswordRequest request) {
        var tokenPair = service.createInitialPassword(PhoneNumber.of(request.phoneNumber()), request.password());
        return TokenPairResponse.from(tokenPair);
    }
}
