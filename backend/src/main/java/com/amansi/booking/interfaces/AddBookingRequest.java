package com.amansi.booking.interfaces;

import com.amansi.booking.application.AddedBooking;
import com.amansi.booking.domain.AddedGuest;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Set;
import java.util.UUID;

public record AddBookingRequest(
    @NotNull UUID requestId,
    @NotNull UUID locationId,
    @NotNull LocalDate date,
    @NotNull LocalTime time,
    @Min(1) @Max(1000) int partySize,
    @NotBlank @Size(max = AddedGuest.MAX_NAME_LENGTH) String name,
    @NotBlank String contactPhone,
    @Nullable @Size(min = 1, max = 20) Set<@NotNull UUID> tableIds) {

    AddedBooking addedBy(UUID staffId) {
        return new AddedBooking(
            AddedGuest.named(name, staffId, requestId), PhoneNumber.of(contactPhone.trim()), locationId, date, time,
            partySize, tableIds);
    }
}
