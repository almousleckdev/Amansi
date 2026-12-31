package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDate;
import java.util.List;

public record UpdateBookingSettingsRequest(
    @NotNull Boolean acceptsBookings,
    @NotNull Integer visitMinutes,
    @NotNull Integer minNoticeHours,
    @NotNull Integer largestParty,
    @NotNull @Size(max = 400) List<@NotNull LocalDate> closedDays) {
}
