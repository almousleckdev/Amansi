package com.amansi.booking.application;

import com.amansi.booking.domain.Occasion;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;
import java.util.UUID;

public record NewBooking(
    UUID locationId,
    LocalDate date,
    LocalTime time,
    int partySize,
    Occasion occasion,
    @Nullable String note,
    PhoneNumber contactPhone,
    List<RequestedItem> items) {

    public record RequestedItem(UUID productId, List<UUID> optionIds, int quantity) {
    }
}
