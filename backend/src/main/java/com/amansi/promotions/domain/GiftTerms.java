package com.amansi.promotions.domain;

public record GiftTerms(long amount, long minimumOrder) {

    public GiftTerms {
        if (amount <= 0) {
            throw new IllegalArgumentException("the coupon amount must be positive");
        }
        if (minimumOrder < amount) {
            throw new IllegalArgumentException("the minimum order must be at least the coupon amount");
        }
    }
}
