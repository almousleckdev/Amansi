package com.amansi.platform.api;

import org.springframework.context.annotation.Profile;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestBody;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;

@RestController
@Profile("test")
class DiagnosticController {

    @GetMapping("/diagnostics/domain-error")
    void domainError() {
        throw new DomainException("simulated domain rule violation");
    }

    @GetMapping("/diagnostics/not-found")
    void notFound() {
        throw new ResourceNotFoundException("simulated missing resource");
    }

    @PostMapping("/diagnostics/validate")
    void validate(@Valid @RequestBody ValidatedRequest request) {
    }

    @GetMapping("/diagnostics/rate-limited")
    void rateLimited() {
        throw new RateLimitedException("simulated rate limit");
    }

    @GetMapping("/diagnostics/expired-resource")
    void expiredResource() {
        throw new ExpiredResourceException("simulated expired resource");
    }

    @GetMapping("/diagnostics/invalid-credentials")
    void invalidCredentials() {
        throw new InvalidCredentialsException("simulated invalid credentials");
    }

    @GetMapping("/diagnostics/account-not-approved")
    void accountNotApproved() {
        throw new AccountNotApprovedException("simulated account not approved");
    }

    @GetMapping("/diagnostics/data-integrity-violation")
    void dataIntegrityViolation() {
        throw new DataIntegrityViolationException("simulated constraint violation");
    }

    @GetMapping("/diagnostics/account-locked")
    void accountLocked() {
        throw new AccountLockedException("simulated account locked");
    }

    @GetMapping("/diagnostics/authorization-denied")
    void authorizationDenied() {
        throw new AuthorizationDeniedException("simulated authorization denied");
    }

    record ValidatedRequest(@NotBlank String requiredField) {
    }
}
