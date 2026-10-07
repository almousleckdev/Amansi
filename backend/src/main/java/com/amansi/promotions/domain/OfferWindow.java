package com.amansi.promotions.domain;

import java.time.Instant;

public record OfferWindow(Instant from, Instant until) {

    public OfferWindow {
        if (!until.isAfter(from)) {
            throw new IllegalArgumentException("the offer must end after it starts");
        }
    }

    public boolean contains(Instant moment) {
        return !moment.isBefore(from) && moment.isBefore(until);
    }
}
