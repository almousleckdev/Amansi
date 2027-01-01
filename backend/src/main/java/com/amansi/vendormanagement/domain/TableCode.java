package com.amansi.vendormanagement.domain;

import java.security.SecureRandom;
import java.util.HexFormat;
import java.util.regex.Pattern;

public record TableCode(String value) {

    private static final int RANDOM_BYTES = 12;
    private static final Pattern FORMAT = Pattern.compile("[0-9a-f]{" + 2 * RANDOM_BYTES + "}");
    private static final SecureRandom RANDOM = new SecureRandom();

    public TableCode {
        if (!isWellFormed(value)) {
            throw new IllegalArgumentException("not a table code");
        }
    }

    public static boolean isWellFormed(String value) {
        return FORMAT.matcher(value).matches();
    }

    public static TableCode random() {
        var bytes = new byte[RANDOM_BYTES];
        RANDOM.nextBytes(bytes);
        return new TableCode(HexFormat.of().formatHex(bytes));
    }
}
