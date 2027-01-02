package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class SeatOccupancyTests {

    private static Instant at(String time) {
        return Instant.parse("2026-10-10T" + time + ":00Z");
    }

    private static AcceptedVisit visit(String from, String until, int guests) {
        return new AcceptedVisit(at(from), at(until), guests, Set.of(), false);
    }

    @Test
    void anEmptyRoomHasNoGuests() {
        assertThat(new SeatOccupancy(List.of()).mostGuestsBetween(at("19:00"), at("21:00"))).isZero();
    }

    @Test
    void aVisitCountsWhereverItOverlaps() {
        var occupancy = new SeatOccupancy(List.of(visit("19:00", "21:00", 8)));

        assertThat(occupancy.mostGuestsBetween(at("18:00"), at("20:00"))).isEqualTo(8);
        assertThat(occupancy.mostGuestsBetween(at("20:30"), at("22:30"))).isEqualTo(8);
        assertThat(occupancy.mostGuestsBetween(at("17:00"), at("23:00"))).isEqualTo(8);
    }

    @Test
    void aVisitThatEndsWhenAnotherStartsDoesNotCount() {
        var occupancy = new SeatOccupancy(List.of(visit("19:00", "21:00", 8)));

        assertThat(occupancy.mostGuestsBetween(at("21:00"), at("23:00"))).isZero();
        assertThat(occupancy.mostGuestsBetween(at("17:00"), at("19:00"))).isZero();
    }

    @Test
    void visitsThatFollowEachOtherCountOnceEach() {
        var occupancy = new SeatOccupancy(List.of(visit("17:00", "19:00", 6), visit("19:00", "21:00", 7)));

        assertThat(occupancy.mostGuestsBetween(at("18:00"), at("20:00"))).isEqualTo(7);
    }

    @Test
    void visitsAtTheSameTimeAddUp() {
        var occupancy = new SeatOccupancy(List.of(
            visit("18:00", "20:00", 3), visit("19:00", "21:00", 4), visit("20:00", "22:00", 5)));

        assertThat(occupancy.mostGuestsBetween(at("18:00"), at("22:00"))).isEqualTo(9);
    }
}
