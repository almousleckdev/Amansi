package com.amansi.promotions.domain;

public record FundingSplit(long platform, long vendor) {

    public FundingSplit {
        if (platform < 0 || vendor < 0) {
            throw new IllegalArgumentException("a funding share cannot be negative");
        }
    }

    public long total() {
        return platform + vendor;
    }
}
