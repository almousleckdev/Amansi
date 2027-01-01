package com.amansi.promotions.domain;

public record CouponBudget(long total, long committed) {

    public long left() {
        return Math.max(0, total - committed);
    }

    public boolean covers(long amount) {
        return amount <= left();
    }
}
