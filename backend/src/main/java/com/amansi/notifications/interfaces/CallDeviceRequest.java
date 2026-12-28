package com.amansi.notifications.interfaces;

import com.amansi.notifications.domain.ApplePushEnvironment;
import com.amansi.notifications.domain.PushPlatform;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

public record CallDeviceRequest(
    @NotNull PushPlatform platform,
    @NotBlank @Size(max = 4096) String token,
    @Nullable ApplePushEnvironment environment) {
}
