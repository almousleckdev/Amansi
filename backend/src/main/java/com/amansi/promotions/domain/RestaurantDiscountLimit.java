package com.amansi.promotions.domain;

public final class RestaurantDiscountLimit {

    static final long MAX_BASIS_POINTS = 7_000;
    private static final long BASIS_POINTS = 10_000;

    private RestaurantDiscountLimit() {
    }

    public static long of(long amount) {
        return Math.floorDiv(Math.multiplyExact(amount, MAX_BASIS_POINTS), BASIS_POINTS);
    }
}
