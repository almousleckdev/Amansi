package com.amansi.booking.domain;

import java.time.Instant;

public record AcceptedVisit(Instant startsAt, Instant endsAt, int guests) {

    boolean isPresentAt(Instant moment) {
        return !moment.isBefore(startsAt) && moment.isBefore(endsAt);
    }
}
