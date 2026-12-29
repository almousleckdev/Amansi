package com.amansi.vendormanagement.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.application.VendorStaffAuthenticationService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/vendor/auth")
public class VendorStaffAuthController {

    private final VendorStaffAuthenticationService service;

    public VendorStaffAuthController(VendorStaffAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/otp/request")
    @ResponseStatus(HttpStatus.ACCEPTED)
    public void requestOtp(@Valid @RequestBody PhoneOtpRequest request, HttpServletRequest httpRequest) {
        service.requestPhoneOtp(PhoneNumber.of(request.phoneNumber()), httpRequest.getRemoteAddr());
    }

    @PostMapping("/otp/verify")
    public VendorStaffAuthenticationResponse verifyOtp(@Valid @RequestBody OtpVerifyRequest request) {
        var result = service.verifyPhoneOtpAndAuthenticate(
            PhoneNumber.of(request.phoneNumber()), request.code(), LoginDevice.slotOf(request.device()));
        return VendorStaffAuthenticationResponse.from(result);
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
    public VendorStaffAuthenticationResponse loginWithPassword(@Valid @RequestBody PasswordLoginRequest request) {
        var result = service.loginWithPassword(
            PhoneNumber.of(request.phoneNumber()), request.password(), LoginDevice.slotOf(request.device()));
        return VendorStaffAuthenticationResponse.from(result);
    }
}
