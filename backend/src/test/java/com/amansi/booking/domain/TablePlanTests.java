package com.amansi.booking.domain;

import org.junit.jupiter.api.Test;

import java.time.Instant;
import java.util.List;
import java.util.Set;
import java.util.UUID;

import static org.assertj.core.api.Assertions.assertThat;

class TablePlanTests {

    private static final SeatingTable TWO = new SeatingTable(UUID.randomUUID(), 1, 2);
    private static final SeatingTable OTHER_TWO = new SeatingTable(UUID.randomUUID(), 2, 2);
    private static final SeatingTable FOUR = new SeatingTable(UUID.randomUUID(), 3, 4);
    private static final Instant SEVEN = at("19:00");
    private static final Instant NINE = at("21:00");

    private static Instant at(String time) {
        return Instant.parse("2026-10-10T" + time + ":00Z");
    }

    private static TablePlan plan() {
        return new TablePlan(List.of(FOUR, OTHER_TWO, TWO));
    }

    private static SeatOccupancy taken(String from, String until, int guests, UUID... tables) {
        return new SeatOccupancy(List.of(new AcceptedVisit(at(from), at(until), guests, Set.of(tables), false)));
    }

    private static Set<UUID> proposal(int guests, SeatOccupancy occupancy) {
        return plan().propose(guests, occupancy, SEVEN, NINE);
    }

    private static final SeatOccupancy EMPTY = new SeatOccupancy(List.of());

    @Test
    void theSmallestTableThatFitsWithTheLowestNumberIsProposed() {
        assertThat(proposal(1, EMPTY)).containsExactly(TWO.id());
        assertThat(proposal(3, EMPTY)).containsExactly(FOUR.id());
    }

    @Test
    void aGroupThatFitsOneTableNeverGetsTwo() {
        assertThat(proposal(4, taken("18:00", "20:00", 2, FOUR.id()))).isEmpty();
    }

    @Test
    void aGroupLargerThanEveryTableGetsTheFewestSeatsThatSuffice() {
        assertThat(proposal(6, EMPTY)).containsExactlyInAnyOrder(FOUR.id(), TWO.id());
        assertThat(proposal(8, EMPTY)).containsExactlyInAnyOrder(FOUR.id(), TWO.id(), OTHER_TWO.id());
        assertThat(proposal(9, EMPTY)).isEmpty();
        assertThat(proposal(6, taken("20:00", "22:00", 2, FOUR.id()))).isEmpty();
    }

    @Test
    void aTableIsFreeAsSoonAsTheEarlierVisitEnds() {
        assertThat(proposal(4, taken("17:00", "19:00", 4, FOUR.id()))).containsExactly(FOUR.id());
        assertThat(proposal(4, taken("21:00", "23:00", 4, FOUR.id()))).containsExactly(FOUR.id());
    }

    @Test
    void aVisitWithoutATableKeepsOneThatWouldFitIt() {
        assertThat(proposal(4, taken("18:00", "20:00", 3))).isEmpty();
        assertThat(proposal(2, taken("18:00", "20:00", 2))).containsExactly(OTHER_TWO.id());
        assertThat(proposal(1, taken("18:00", "20:00", 30))).isEmpty();
    }

    @Test
    void aLocationWithoutTablesInUseSeatsNobody() {
        assertThat(new TablePlan(List.of()).hasRoomFor(1, EMPTY, SEVEN, NINE)).isFalse();
    }
}
