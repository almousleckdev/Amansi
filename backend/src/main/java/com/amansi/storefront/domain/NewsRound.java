package com.amansi.storefront.domain;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

public record NewsRound(Instant startedAt, UUID lastCustomerId, boolean finished) {

    private static final Duration BETWEEN_ROUNDS = Duration.ofHours(1);
    private static final UUID BEFORE_EVERYONE = new UUID(0, 0);

    public static NewsRound startingAt(Instant now) {
        return new NewsRound(now, BEFORE_EVERYONE, false);
    }

    public boolean isResting(Instant now) {
        return finished && now.isBefore(startedAt.plus(BETWEEN_ROUNDS));
    }

    public NewsRound currentAt(Instant now) {
        return finished ? startingAt(now) : this;
    }

    public NewsRound reached(UUID customerId) {
        return new NewsRound(startedAt, customerId, false);
    }

    public NewsRound finish() {
        return new NewsRound(startedAt, lastCustomerId, true);
    }
}
