package com.amansi.notifications.domain;

import java.util.regex.Pattern;

public record AppleActivityToken(String value, ApplePushEnvironment environment) {

    private static final Pattern HEXADECIMAL = Pattern.compile("[0-9a-fA-F]{64,512}");

    public AppleActivityToken {
        if (!HEXADECIMAL.matcher(value).matches()) {
            throw new IllegalArgumentException("a Live Activity token is hexadecimal");
        }
    }
}
