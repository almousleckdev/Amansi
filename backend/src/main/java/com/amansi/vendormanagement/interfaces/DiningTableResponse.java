package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.DiningTable;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DiningTableResponse(UUID id, int number, int seats, @Nullable String area, boolean active, String link) {

    static DiningTableResponse from(DiningTable table, TableCardLinks links) {
        return new DiningTableResponse(
            table.id(), table.number(), table.seats(), table.area(), table.active(), links.linkTo(table.code()));
    }
}
