package com.amansi.sharedkernel;

import java.util.UUID;
import java.util.regex.Pattern;

public record Email(String value) {

    private static final Pattern SHAPE = Pattern.compile("^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$");

    public Email {
        if (value == null || !SHAPE.matcher(value).matches()) {
            throw new IllegalArgumentException("email must be a valid address: " + value);
        }
    }

    public static Email of(String value) {
        return new Email(value);
    }

    public static Email erasedFor(UUID ownerId) {
        return new Email("erased-" + ownerId + "@amansi.invalid");
    }
}
