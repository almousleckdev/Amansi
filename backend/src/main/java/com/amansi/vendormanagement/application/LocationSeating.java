package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.DiningTable;
import org.springframework.modulith.NamedInterface;

import java.util.List;

@NamedInterface
public record LocationSeating(int seatCount, boolean usesTables, List<BookableTable> tables) {

    static LocationSeating of(int seatCount, List<DiningTable> tables) {
        return new LocationSeating(
            seatCount, !tables.isEmpty(), tables.stream().filter(DiningTable::active).map(BookableTable::of).toList());
    }

    public int seatsInUse() {
        return usesTables ? tables.stream().mapToInt(BookableTable::seats).sum() : seatCount;
    }

    boolean canSeatGuests() {
        return usesTables ? !tables.isEmpty() : seatCount > 0;
    }
}
