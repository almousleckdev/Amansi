package com.amansi.platform.api;

import org.junit.jupiter.api.Test;
import org.springframework.http.HttpStatus;
import org.springframework.mock.web.MockHttpServletRequest;

import static org.assertj.core.api.Assertions.assertThat;

class ProviderUnavailableMappingTests {

    private final GlobalExceptionHandler handler = new GlobalExceptionHandler();

    @Test
    void aProviderFailureIsABadGatewayWithAFixedCode() {
        var problem = handler.handleProviderUnavailable(
            new ProviderUnavailableException("payment provider is unavailable"), new MockHttpServletRequest("POST", "/x"));

        assertThat(problem.getStatus()).isEqualTo(HttpStatus.BAD_GATEWAY.value());
        assertThat(problem.getDetail()).isEqualTo("payment provider is unavailable");
        assertThat(problem.getProperties()).containsEntry("code", "PROVIDER_UNAVAILABLE");
    }
}
