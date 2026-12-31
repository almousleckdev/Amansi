package com.amansi.booking.interfaces;

import com.amansi.vendormanagement.application.BookableTable;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record BookedTableResponse(UUID id, int number, int seats, @Nullable String area) {

    static BookedTableResponse from(BookableTable table) {
        return new BookedTableResponse(table.id(), table.number(), table.seats(), table.area());
    }
}
