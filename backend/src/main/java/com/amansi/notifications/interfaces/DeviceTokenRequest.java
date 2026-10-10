package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.PushPlatform;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;

public record DeviceTokenRequest(
    @NotBlank @Size(max = 4096) String token,
    @NotNull PushPlatform platform,
    @NotBlank @Pattern(regexp = "^[A-Za-z]{2}([-_][A-Za-z]{2,4})?$") String locale) {
}
