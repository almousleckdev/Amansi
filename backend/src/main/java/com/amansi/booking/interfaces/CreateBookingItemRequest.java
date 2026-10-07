package com.amansi.booking.interfaces;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import java.util.List;
import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record CreateBookingItemRequest(
    @NotNull UUID productId, @Nullable List<UUID> optionIds,
    @Min(1) @Max(com.amansi.booking.domain.BookingItem.MAX_QUANTITY) int quantity) {
}
