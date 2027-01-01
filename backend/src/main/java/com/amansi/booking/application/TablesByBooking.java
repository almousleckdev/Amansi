package com.amansi.booking.application;

import com.amansi.vendormanagement.application.BookableTable;

import java.util.Collection;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

final class TablesByBooking {

    private TablesByBooking() {
    }

    static Map<UUID, List<BookableTable>> of(
            Map<UUID, List<UUID>> tableIds, Function<Collection<UUID>, Map<UUID, BookableTable>> reader) {
        var known = reader.apply(tableIds.values().stream().flatMap(List::stream).distinct().toList());
        return tableIds.entrySet().stream().collect(Collectors.toMap(
            Map.Entry::getKey,
            entry -> entry.getValue().stream().map(known::get).filter(Objects::nonNull)
                .sorted(Comparator.comparingInt(BookableTable::number)).toList()));
    }
}
