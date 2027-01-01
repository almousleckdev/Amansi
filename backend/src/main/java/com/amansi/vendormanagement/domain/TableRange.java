package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Set;
import java.util.stream.IntStream;

public record TableRange(int first, int last, int seats, @Nullable String area) {

    public static final int MOST_TABLES = 200;

    public TableRange {
        if (first < 1 || last < first || last > DiningTable.LARGEST_NUMBER) {
            throw new IllegalArgumentException("table numbers go from 1 to " + DiningTable.LARGEST_NUMBER + ", smallest first");
        }
        if (last - first >= MOST_TABLES) {
            throw new IllegalArgumentException("at most " + MOST_TABLES + " tables are added at once");
        }
    }

    public List<DiningTable> newTablesAt(Location location, Set<Integer> numbersInUse) {
        return IntStream.rangeClosed(first, last)
            .filter(number -> !numbersInUse.contains(number))
            .mapToObj(number -> DiningTable.at(location, number, seats, area))
            .toList();
    }
}
