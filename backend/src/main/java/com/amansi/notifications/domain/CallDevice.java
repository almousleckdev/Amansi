package com.amansi.notifications.domain;

import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;
import java.util.regex.Pattern;

public record CallDevice(
    UUID accountId, CallApp app, PushPlatform platform, String token, @Nullable ApplePushEnvironment appleEnvironment,
    String sessionId, Instant updatedAt) {

    private static final Pattern APPLE_TOKEN = Pattern.compile("[0-9a-fA-F]{64,200}");

    public CallDevice {
        switch (platform) {
            case WEB -> throw new IllegalArgumentException("a browser cannot ring");
            case IOS -> {
                if (appleEnvironment == null || !APPLE_TOKEN.matcher(token).matches()) {
                    throw new IllegalArgumentException("an iPhone needs a call token and its Apple environment");
                }
            }
            case ANDROID -> {
                if (appleEnvironment != null) {
                    throw new IllegalArgumentException("only an iPhone has an Apple environment");
                }
            }
        }
    }
}
