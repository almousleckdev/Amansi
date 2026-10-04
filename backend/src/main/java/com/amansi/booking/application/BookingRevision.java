package com.amansi.booking.application;

import com.amansi.booking.application.NewBooking.RequestedItem;
import com.amansi.booking.domain.Occasion;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.List;

public record BookingRevision(
    LocalDate date,
    LocalTime time,
    int partySize,
    Occasion occasion,
    @Nullable String note,
    PhoneNumber contactPhone,
    List<RequestedItem> items) {
}
