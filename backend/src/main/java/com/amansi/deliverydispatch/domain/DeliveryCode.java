package com.amansi.deliverydispatch.domain;

import java.security.MessageDigest;
import java.util.random.RandomGenerator;

import static java.nio.charset.StandardCharsets.UTF_8;

public final class DeliveryCode {

    public static final int LENGTH = 4;

    private DeliveryCode() {
    }

    public static String generate(RandomGenerator random) {
        return String.format("%0" + LENGTH + "d", random.nextInt((int) Math.pow(10, LENGTH)));
    }

    public static boolean matches(String expected, String provided) {
        return MessageDigest.isEqual(expected.getBytes(UTF_8), provided.trim().getBytes(UTF_8));
    }
}
