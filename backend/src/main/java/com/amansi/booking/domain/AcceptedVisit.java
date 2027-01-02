package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public record AcceptedVisit(Instant startsAt, Instant endsAt, int guests, Set<UUID> tables, boolean wholeAddress) {

    public AcceptedVisit {
        tables = Set.copyOf(tables);
    }

    boolean isPresentAt(Instant moment) {
        return !moment.isBefore(startsAt) && moment.isBefore(endsAt);
    }

    boolean overlaps(Instant from, Instant until) {
        return startsAt.isBefore(until) && endsAt.isAfter(from);
    }
}
