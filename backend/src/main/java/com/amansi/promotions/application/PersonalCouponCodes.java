package com.amansi.promotions.application;

import java.security.SecureRandom;

final class PersonalCouponCodes {

    private static final String ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
    private static final int RANDOM_LENGTH = 8;

    private final SecureRandom random = new SecureRandom();

    String next(String prefix) {
        var code = new StringBuilder(prefix);
        for (int i = 0; i < RANDOM_LENGTH; i++) {
            code.append(ALPHABET.charAt(random.nextInt(ALPHABET.length())));
        }
        return code.toString();
    }
}
