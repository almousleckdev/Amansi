package com.amansi.booking.interfaces;

import com.amansi.booking.application.TableChoice;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record TableChoiceResponse(
    UUID id, int number, int seats, @Nullable String area, boolean free, boolean proposed) {

    static TableChoiceResponse from(TableChoice choice) {
        var table = choice.table();
        return new TableChoiceResponse(
            table.id(), table.number(), table.seats(), table.area(), choice.free(), choice.proposed());
    }
}
