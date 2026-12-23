package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverAuthenticationService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/driver/auth")
public class DriverAuthController {

    private final DriverAuthenticationService service;

    public DriverAuthController(DriverAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestOtp(@Valid @RequestBody PhoneOtpRequest request, HttpServletRequest httpRequest) {
        service.requestPhoneOtp(PhoneNumber.of(request.phoneNumber()), httpRequest.getRemoteAddr());
    }

    @PostMapping("/otp/verify")
    public DriverAuthenticationResponse verifyOtp(@Valid @RequestBody OtpVerifyRequest request) {
        var result = service.verifyPhoneOtpAndAuthenticate(PhoneNumber.of(request.phoneNumber()), request.code());
        return DriverAuthenticationResponse.from(result);
    }

    @GetMapping("/status")
    public DriverStatusResponse status() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return DriverStatusResponse.from(service.statusOf(accountId));
    }

    @PostMapping("/refresh")
    public TokenPairResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return TokenPairResponse.from(service.refresh(request.refreshToken()));
    }

    @PostMapping("/password/set")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void setPassword(@Valid @RequestBody SetPasswordRequest request) {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.setPassword(accountId, request.password());
    }

    @PostMapping("/password/login")
    public DriverAuthenticationResponse loginWithPassword(@Valid @RequestBody PasswordLoginRequest request) {
        var result = service.loginWithPassword(PhoneNumber.of(request.phoneNumber()), request.password());
        return DriverAuthenticationResponse.from(result);
    }
}
