package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.AppleActivityToken;
import com.amansi.notifications.domain.ApplePushEnvironment;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

public record AppleActivityTokenRequest(
    @NotBlank @Size(max = 512) String token, @NotNull ApplePushEnvironment environment) {

    AppleActivityToken toToken() {
        return new AppleActivityToken(token, environment);
    }
}
