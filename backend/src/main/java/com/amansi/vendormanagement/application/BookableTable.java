package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.DiningTable;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record BookableTable(UUID id, int number, int seats, @Nullable String area) {

    static BookableTable of(DiningTable table) {
        return new BookableTable(table.id(), table.number(), table.seats(), table.area());
    }
}
