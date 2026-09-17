package com.amansi.platform.api;

import org.springframework.context.annotation.Profile;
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

    record ValidatedRequest(@NotBlank String requiredField) {
    }
}
