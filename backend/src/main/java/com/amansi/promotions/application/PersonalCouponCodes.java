package com.amansi.promotions.application;

import java.security.SecureRandom;

final class PersonalCouponCodes {

    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int RANDOM_LENGTH = 8;
    private static final String PREFIX = "RF";

    private final SecureRandom random = new SecureRandom();

    String next() {
        var code = new StringBuilder(PREFIX);
        for (int i = 0; i < RANDOM_LENGTH; i++) {
            code.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return code.toString();
    }
}
