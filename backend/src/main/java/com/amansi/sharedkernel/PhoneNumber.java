package com.amansi.sharedkernel;

import org.jspecify.annotations.Nullable;

import java.util.UUID;
import java.util.regex.Pattern;

public record PhoneNumber(String value) {

    private static final String ERASED_PREFIX = "+999";
    private static final long ERASED_RANGE = 100_000_000_000L;
    private static final String MALI_PREFIX = "+223";
    private static final String STARS = "******";
    private static final int SHORTEST_LOCAL_NUMBER = 7;
    private static final Pattern E164 = Pattern.compile("^\\+[1-9]\\d{7,14}$");

    public PhoneNumber {
        if (value == null || !E164.matcher(value).matches()) {
            throw new IllegalArgumentException("phone number must be in E.164 format: " + value);
        }
    }

    public static PhoneNumber of(String value) {
        return new PhoneNumber(value);
    }

    public static @Nullable String hidden(@Nullable String number) {
        if (number == null) {
            return null;
        }
        var local = number.startsWith(MALI_PREFIX)
            ? number.substring(MALI_PREFIX.length())
            : number.replaceFirst("^\\+", "");
        return local.length() < SHORTEST_LOCAL_NUMBER
            ? STARS
            : local.charAt(0) + STARS + local.charAt(local.length() - 1);
    }

    public static PhoneNumber erasedFor(UUID accountId) {
        var digits = Math.floorMod(accountId.getLeastSignificantBits(), ERASED_RANGE);
        return new PhoneNumber(ERASED_PREFIX + String.format("%011d", digits));
    }
}
