package com.amansi.platform.api;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
class DiagnosticController {

    @GetMapping("/diagnostics/domain-error")
    void domainError() {
        throw new DomainException("simulated domain rule violation");
    }

    @GetMapping("/diagnostics/not-found")
    void notFound() {
        throw new ResourceNotFoundException("simulated missing resource");
    }
}
