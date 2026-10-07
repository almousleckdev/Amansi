package com.amansi.cartordering.domain;

import java.util.random.RandomGenerator;
import java.util.regex.Pattern;

public final class OrderReference {

    private static final String PREFIX = "AMS-";
    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int LENGTH = 8;
    private static final Pattern FORMAT = Pattern.compile("AMS-[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]{8}");

    private OrderReference() {
    }

    public static String generate(RandomGenerator random) {
        var reference = new StringBuilder(PREFIX);
        for (int i = 0; i < LENGTH; i++) {
            reference.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return reference.toString();
    }

    public static boolean isValid(String reference) {
        return FORMAT.matcher(reference).matches();
    }
}
