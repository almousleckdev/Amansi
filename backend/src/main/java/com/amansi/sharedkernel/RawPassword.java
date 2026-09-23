package com.amansi.sharedkernel;

public record RawPassword(String value) {

    private static final int MIN_LENGTH = 8;

    public RawPassword {
        if (value == null || value.length() < MIN_LENGTH) {
            throw new IllegalArgumentException("password must be at least %d characters".formatted(MIN_LENGTH));
        }
    }

    public static RawPassword of(String value) {
        return new RawPassword(value);
    }
}
