package com.amansi.booking.domain;

import java.time.Instant;
import java.util.ArrayList;
import java.util.Collection;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Collectors;

public record TablePlan(List<SeatingTable> tables) implements SeatingPlan {

    private static final Comparator<SeatingTable> SMALLEST_FIRST =
        Comparator.comparingInt(SeatingTable::seats).thenComparingInt(SeatingTable::number);

    public TablePlan {
        tables = tables.stream().sorted(SMALLEST_FIRST).toList();
    }

    @Override
    public boolean hasRoomFor(int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        return !propose(guests, occupancy, from, until).isEmpty();
    }

    @Override
    public int seatsLeft(SeatOccupancy occupancy, Instant from, Instant until) {
        return seatsOf(availableTables(occupancy, from, until));
    }

    @Override
    public Set<UUID> freeTables(SeatOccupancy occupancy, Instant from, Instant until) {
        return idsOf(untakenTables(occupancy, from, until));
    }

    @Override
    public Set<UUID> propose(int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        return idsOf(choose(guests, availableTables(occupancy, from, until)));
    }

    @Override
    public void requireSeats(Set<UUID> chosen, int guests, SeatOccupancy occupancy, Instant from, Instant until) {
        var known = tables.stream().filter(table -> chosen.contains(table.id())).toList();
        if (known.size() != chosen.size()) {
            throw new BookingRuleViolation(BookingRuleViolationReason.UNKNOWN_TABLE, "this table is not in use here");
        }
        if (!freeTables(occupancy, from, until).containsAll(chosen)) {
            throw new BookingRuleViolation(BookingRuleViolationReason.TABLE_TAKEN, "this table is taken at that time");
        }
        if (seatsOf(known) < guests) {
            throw new BookingRuleViolation(BookingRuleViolationReason.TABLES_TOO_SMALL, "these tables do not seat the group");
        }
    }

    private List<SeatingTable> untakenTables(SeatOccupancy occupancy, Instant from, Instant until) {
        if (occupancy.isWholeAddressTakenBetween(from, until)) {
            return List.of();
        }
        var taken = occupancy.between(from, until).stream()
            .flatMap(visit -> visit.tables().stream()).collect(Collectors.toSet());
        return tables.stream().filter(table -> !taken.contains(table.id())).toList();
    }

    private List<SeatingTable> availableTables(SeatOccupancy occupancy, Instant from, Instant until) {
        var available = new ArrayList<>(untakenTables(occupancy, from, until));
        occupancy.between(from, until).stream()
            .filter(visit -> visit.tables().isEmpty())
            .sorted(Comparator.comparingInt(AcceptedVisit::guests).reversed())
            .forEach(visit -> reserveFor(visit.guests(), available));
        return available;
    }

    private void reserveFor(int guests, List<SeatingTable> available) {
        var needed = choose(guests, available);
        available.removeAll(needed.isEmpty() ? List.copyOf(available) : needed);
    }

    private List<SeatingTable> choose(int guests, List<SeatingTable> free) {
        if (tables.isEmpty() || guests <= tables.getLast().seats()) {
            return free.stream().filter(table -> table.seats() >= guests).limit(1).toList();
        }
        return seatsOf(free) >= guests ? combine(guests, free) : List.of();
    }

    private static List<SeatingTable> combine(int guests, List<SeatingTable> free) {
        var left = new ArrayList<>(free);
        var chosen = new ArrayList<SeatingTable>();
        for (var missing = guests; missing > 0; missing -= chosen.getLast().seats()) {
            var needed = missing;
            var next = left.stream().filter(table -> table.seats() >= needed).findFirst().orElseGet(left::getLast);
            left.remove(next);
            chosen.add(next);
        }
        return chosen;
    }

    private static int seatsOf(Collection<SeatingTable> some) {
        return some.stream().mapToInt(SeatingTable::seats).sum();
    }

    private static Set<UUID> idsOf(Collection<SeatingTable> some) {
        return some.stream().map(SeatingTable::id).collect(Collectors.toCollection(HashSet::new));
    }
}
