package com.amansi.loyalty.domain;

public record LoyaltyFigures(long openCards, long giftsGiven) {

    public static final LoyaltyFigures NONE = new LoyaltyFigures(0, 0);
}
