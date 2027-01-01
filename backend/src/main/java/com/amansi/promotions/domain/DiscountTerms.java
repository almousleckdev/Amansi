package com.amansi.promotions.domain;

import org.jspecify.annotations.Nullable;

public record DiscountTerms(
    DiscountTarget target,
    DiscountKind kind,
    long value,
    @Nullable Long maxDiscount,
    @Nullable Long minimumOrder) {

    private static final long BASIS_POINTS = 10_000;

    public DiscountTerms {
        if (value <= 0) {
            throw new IllegalArgumentException("the discount value must be positive");
        }
        if (kind == DiscountKind.PERCENTAGE && value > BASIS_POINTS) {
            throw new IllegalArgumentException("a percentage discount cannot exceed 100%");
        }
        if (kind == DiscountKind.ONE_FREE && value != 1) {
            throw new IllegalArgumentException("one dish is free for each one bought");
        }
        if (isBundle(kind) && (target != DiscountTarget.FOOD || maxDiscount != null)) {
            throw new IllegalArgumentException("a free dish or a set menu is about food and has no largest discount");
        }
        if (maxDiscount != null && maxDiscount <= 0) {
            throw new IllegalArgumentException("the maximum discount must be positive");
        }
        if (minimumOrder != null && minimumOrder <= 0) {
            throw new IllegalArgumentException("the minimum order must be positive");
        }
    }

    public long amountOn(long base) {
        if (base <= 0 || isBundle()) {
            return 0;
        }
        var raw = kind == DiscountKind.PERCENTAGE ? Math.floorDiv(Math.multiplyExact(base, value) + BASIS_POINTS / 2, BASIS_POINTS) : value;
        var capped = maxDiscount == null ? raw : Math.min(raw, maxDiscount);
        return Math.min(capped, base);
    }

    public boolean isBundle() {
        return isBundle(kind);
    }

    private static boolean isBundle(DiscountKind kind) {
        return kind == DiscountKind.ONE_FREE || kind == DiscountKind.SET_PRICE;
    }

    public boolean isPercentage() {
        return kind == DiscountKind.PERCENTAGE;
    }
}
