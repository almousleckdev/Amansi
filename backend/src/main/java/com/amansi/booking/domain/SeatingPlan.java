package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public interface SeatingPlan {

    boolean hasRoomFor(int guests, SeatOccupancy occupancy, Instant from, Instant until);

    int seatsLeft(SeatOccupancy occupancy, Instant from, Instant until);

    Set<UUID> freeTables(SeatOccupancy occupancy, Instant from, Instant until);

    Set<UUID> propose(int guests, SeatOccupancy occupancy, Instant from, Instant until);

    void requireSeats(Set<UUID> tables, int guests, SeatOccupancy occupancy, Instant from, Instant until);
}
