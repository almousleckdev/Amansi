package com.amansi.reviews.domain;

public record Rating(int value) {

    public static final int MIN = 1;
    public static final int MAX = 5;
    public static final int POSITIVE_FROM = 4;
    public static final int NEGATIVE_UP_TO = 2;

    public Rating {
        if (value < MIN || value > MAX) {
            throw new IllegalArgumentException("a rating must be between " + MIN + " and " + MAX);
        }
    }

    public boolean isPositive() {
        return value >= POSITIVE_FROM;
    }

    public boolean isNegative() {
        return value <= NEGATIVE_UP_TO;
    }
}
