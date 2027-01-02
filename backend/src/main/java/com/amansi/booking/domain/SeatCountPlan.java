package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public record SeatCountPlan(int seats) implements SeatingPlan {

    @Override
    public boolean hasRoomFor(int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        return guests <= seatsLeft(occupancy, from, until);
    }

    @Override
    public int seatsLeft(SeatOccupancy occupancy, Instant from, Instant until) {
        return occupancy.isWholeAddressTakenBetween(from, until)
            ? 0
            : Math.max(0, seats - occupancy.mostGuestsBetween(from, until));
    }

    @Override
    public Set<UUID> freeTables(SeatOccupancy occupancy, Instant from, Instant until) {
        return Set.of();
    }

    @Override
    public Set<UUID> propose(int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        return Set.of();
    }

    @Override
    public void requireSeats(Set<UUID> tables, int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        if (!tables.isEmpty()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.UNKNOWN_TABLE, "this location has no tables");
        }
    }
}
