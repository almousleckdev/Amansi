package com.amansi.cartordering.domain;

public record DeliveryFeeTier(long untilMetersExclusive, long fee) {

    public DeliveryFeeTier {
        if (untilMetersExclusive <= 0 || fee < 0) {
            throw new IllegalArgumentException("invalid delivery fee tier");
        }
    }
}
