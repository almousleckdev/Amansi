package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.DiningTable;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DiningTableResponse(UUID id, int number, int seats, @Nullable String area, boolean active) {

    static DiningTableResponse from(DiningTable table) {
        return new DiningTableResponse(table.id(), table.number(), table.seats(), table.area(), table.active());
    }
}
