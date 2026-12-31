package com.amansi.booking.domain;

import java.time.Duration;

public final class UnansweredRequestRule {

    public static final Duration STAYS_OPEN = Duration.ofHours(24);
    public static final Duration CLOSES_BEFORE_START = Duration.ofHours(1);
    public static final Duration REMINDED_AFTER = Duration.ofHours(1);

    private UnansweredRequestRule() {
    }
}
