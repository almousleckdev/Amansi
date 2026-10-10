package com.amansi.sharedkernel;

import java.util.UUID;
import java.util.regex.Pattern;

public record PhoneNumber(String value) {

    private static final String ERASED_PREFIX = "+999";
    private static final long ERASED_RANGE = 100_000_000_000L;
    private static final Pattern E164 = Pattern.compile("^\\+[1-9]\\d{7,14}$");

    public PhoneNumber {
        if (value == null || !E164.matcher(value).matches()) {
            throw new IllegalArgumentException("phone number must be in E.164 format: " + value);
        }
    }

    public static PhoneNumber of(String value) {
        return new PhoneNumber(value);
    }

    public static PhoneNumber erasedFor(UUID accountId) {
        var digits = Math.floorMod(accountId.getLeastSignificantBits(), ERASED_RANGE);
        return new PhoneNumber(ERASED_PREFIX + String.format("%011d", digits));
    }
}
