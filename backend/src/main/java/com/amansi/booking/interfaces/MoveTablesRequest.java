package com.amansi.booking.interfaces;

import com.amansi.booking.domain.Booking;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.util.Set;
import java.util.UUID;

public record MoveTablesRequest(
    @NotEmpty @Size(max = 20) Set<@NotNull UUID> tableIds,
    @Nullable @Size(max = Booking.MAX_REASON_LENGTH) String message) {
}
