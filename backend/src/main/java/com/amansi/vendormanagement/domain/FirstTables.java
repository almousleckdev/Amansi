package com.amansi.vendormanagement.domain;

import java.util.List;
import java.util.stream.IntStream;

public record FirstTables(int ofTwo, int ofFour, int ofEight) {

    private static final int MOST_TABLES = 200;

    public FirstTables {
        if (ofTwo < 0 || ofFour < 0 || ofEight < 0) {
            throw new IllegalArgumentException("a number of tables cannot be negative");
        }
        var total = (long) ofTwo + ofFour + ofEight;
        if (total < 1 || total > MOST_TABLES) {
            throw new IllegalArgumentException("a location starts with 1 to " + MOST_TABLES + " tables");
        }
    }

    public List<DiningTable> at(Location location) {
        return IntStream.rangeClosed(1, ofTwo + ofFour + ofEight)
            .mapToObj(number -> DiningTable.at(location, number, seatsOf(number), null))
            .toList();
    }

    private int seatsOf(int number) {
        if (number <= ofTwo) {
            return 2;
        }
        return number <= ofTwo + ofFour ? 4 : 8;
    }
}
