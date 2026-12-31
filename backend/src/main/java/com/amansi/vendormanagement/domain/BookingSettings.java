package com.amansi.vendormanagement.domain;

import java.time.Duration;
import java.time.LocalDate;
import java.util.List;
import java.util.Set;

public record BookingSettings(
    boolean acceptsBookings, Duration visit, Duration minNotice, int largestParty, Set<LocalDate> closedDays) {

    public static final int LARGEST_PARTY = 20;

    private static final Duration SHORTEST_VISIT = Duration.ofHours(1);
    private static final Duration LONGEST_VISIT = Duration.ofHours(4);
    private static final long VISIT_STEP_MINUTES = 30;
    private static final Duration SHORTEST_NOTICE = Duration.ofHours(2);
    private static final Duration LONGEST_NOTICE = Duration.ofHours(48);

    public BookingSettings {
        if (visit.compareTo(SHORTEST_VISIT) < 0 || visit.compareTo(LONGEST_VISIT) > 0
                || visit.toMinutes() % VISIT_STEP_MINUTES != 0) {
            throw new IllegalArgumentException("a table is kept 1 to 4 hours, by half hours");
        }
        if (minNotice.compareTo(SHORTEST_NOTICE) < 0 || minNotice.compareTo(LONGEST_NOTICE) > 0) {
            throw new IllegalArgumentException("a booking is made 2 to 48 hours ahead at the latest");
        }
        if (largestParty < 1 || largestParty > LARGEST_PARTY) {
            throw new IllegalArgumentException("the largest group is 1 to " + LARGEST_PARTY + " guests");
        }
        closedDays = Set.copyOf(closedDays);
    }

    public static BookingSettings usual() {
        return new BookingSettings(true, Duration.ofHours(2), SHORTEST_NOTICE, LARGEST_PARTY, Set.of());
    }

    public static BookingSettings chosenOn(
            LocalDate today, boolean acceptsBookings, Duration visit, Duration minNotice, int largestParty,
            List<LocalDate> closedDays) {
        var lastDay = today.plusYears(1);
        if (closedDays.stream().anyMatch(day -> day.isAfter(lastDay))) {
            throw new IllegalArgumentException("a day can be closed at most one year ahead");
        }
        var coming = closedDays.stream().filter(day -> !day.isBefore(today)).toList();
        return new BookingSettings(acceptsBookings, visit, minNotice, largestParty, Set.copyOf(coming));
    }

    public List<LocalDate> closedDaysFrom(LocalDate today) {
        return closedDays.stream().filter(day -> !day.isBefore(today)).sorted().toList();
    }

    public boolean isClosedOn(LocalDate day) {
        return closedDays.contains(day);
    }
}
