package com.amansi.booking.interfaces;

import com.amansi.booking.application.BookingRevision;
import com.amansi.booking.domain.Booking;
import com.amansi.booking.domain.Occasion;
import com.amansi.sharedkernel.PhoneNumber;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public record ReviseBookingRequest(
    @NotNull LocalDate date,
    @NotNull LocalTime time,
    @Min(1) @Max(1000) int partySize,
    @NotNull Occasion occasion,
    @Nullable @Size(max = Booking.MAX_NOTE_LENGTH) String note,
    @NotBlank String contactPhone,
    @Nullable @Size(max = Booking.MAX_ITEMS) List<CreateBookingRequest.@Valid Item> items) {

    BookingRevision toRevision() {
        return new BookingRevision(
            date, time, partySize, occasion, note, PhoneNumber.of(contactPhone.trim()),
            CreateBookingRequest.requestedItems(items));
    }
}
