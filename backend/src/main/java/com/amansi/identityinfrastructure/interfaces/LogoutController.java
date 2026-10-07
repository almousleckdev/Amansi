package com.amansi.identityinfrastructure.interfaces;

import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class LogoutController {

    private final TokenService tokenService;

    public LogoutController(TokenService tokenService) {
        this.tokenService = tokenService;
    }

    @PostMapping({
        "/api/v1/customer/auth/logout",
        "/api/v1/driver/auth/logout",
        "/api/v1/vendor/auth/logout",
        "/api/v1/admin/auth/logout"})
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void logout() {
        var actor = AuthenticatedActorContext.current().orElseThrow();
        tokenService.revokeSessions(actor.accountId(), actor.actorType());
    }
}
