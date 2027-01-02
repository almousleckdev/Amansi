package com.amansi.booking.interfaces;

import com.amansi.booking.application.NewTableWatch;
import jakarta.validation.constraints.AssertTrue;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.UUID;

public record TableWatchRequest(
    @NotNull UUID locationId, @NotNull LocalDate date, @Min(1) @Max(1000) int partySize, @NotNull LocalTime from,
    @NotNull LocalTime until) {

    @AssertTrue(message = "the last hour comes after the first one")
    boolean isInOrder() {
        return from == null || until == null || !until.isBefore(from);
    }

    NewTableWatch toWatch() {
        return new NewTableWatch(locationId, date, partySize, from, until);
    }
}
