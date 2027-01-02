package com.amansi.booking.domain;

import java.time.Instant;
import java.util.List;
import java.util.stream.Stream;

public record SeatOccupancy(List<AcceptedVisit> visits) {

    public SeatOccupancy {
        visits = List.copyOf(visits);
    }

    public int mostGuestsBetween(Instant from, Instant until) {
        var arrivals = visits.stream().map(AcceptedVisit::startsAt)
            .filter(arrival -> arrival.isAfter(from) && arrival.isBefore(until));
        return Stream.concat(Stream.of(from), arrivals).mapToInt(this::guestsAt).max().orElse(0);
    }

    public boolean hasGuestsBetween(Instant from, Instant until) {
        return !between(from, until).isEmpty();
    }

    boolean isWholeAddressTakenBetween(Instant from, Instant until) {
        return between(from, until).stream().anyMatch(AcceptedVisit::wholeAddress);
    }

    private int guestsAt(Instant moment) {
        return visits.stream().filter(visit -> visit.isPresentAt(moment)).mapToInt(AcceptedVisit::guests).sum();
    }

    List<AcceptedVisit> between(Instant from, Instant until) {
        return visits.stream().filter(visit -> visit.overlaps(from, until)).toList();
    }
}
