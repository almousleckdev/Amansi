package com.amansi.platformadmin.interfaces;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platformadmin.application.AdminAuthenticationService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/admin/auth")
public class AdminAuthController {

    private final AdminAuthenticationService service;

    public AdminAuthController(AdminAuthenticationService service) {
        this.service = service;
    }

    @PostMapping("/login")
    public AdminAuthenticationResponse login(@Valid @RequestBody AdminLoginRequest request, HttpServletRequest httpRequest) {
        var result = service.login(request.username(), request.password(), httpRequest.getRemoteAddr(), httpRequest.getHeader("User-Agent"));
        return AdminAuthenticationResponse.from(result);
    }

    @PostMapping("/refresh")
    public TokenPairResponse refresh(@Valid @RequestBody RefreshRequest request) {
        return TokenPairResponse.from(service.refresh(request.refreshToken()));
    }

    @PostMapping("/password/change")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void changePassword(@Valid @RequestBody ChangePasswordRequest request) {
        var adminId = AuthenticatedActorContext.current().orElseThrow().accountId();
        service.changePassword(adminId, request.password());
    }
}
