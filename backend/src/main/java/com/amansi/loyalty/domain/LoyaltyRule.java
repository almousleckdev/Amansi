package com.amansi.loyalty.domain;

import java.time.Duration;

public final class LoyaltyRule {

    public static final int FEWEST_VISITS = 5;
    public static final int MOST_VISITS = 20;
    public static final Duration GIFT_LASTS = Duration.ofDays(60);
    public static final Duration REMINDED_BEFORE_THE_END = Duration.ofDays(7);
    public static final Duration CARDS_OUTLIVE_THE_PROGRAMME = Duration.ofDays(90);

    private LoyaltyRule() {
    }
}
