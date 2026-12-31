package com.amansi.booking.application;

import com.amansi.booking.domain.AddedGuest;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Set;
import java.util.UUID;

public record AddedBooking(
    AddedGuest guest,
    PhoneNumber contactPhone,
    UUID locationId,
    LocalDate date,
    LocalTime time,
    int partySize,
    @Nullable Set<UUID> chosenTables) {
}
