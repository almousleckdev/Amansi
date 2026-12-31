package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.BookingSettings;

import java.time.LocalDate;
import java.util.List;

public record BookingSettingsResponse(
    boolean acceptsBookings, long visitMinutes, long minNoticeHours, int largestParty, List<LocalDate> closedDays) {

    static BookingSettingsResponse from(BookingSettings settings, LocalDate today) {
        return new BookingSettingsResponse(
            settings.acceptsBookings(), settings.visit().toMinutes(), settings.minNotice().toHours(),
            settings.largestParty(), settings.closedDaysFrom(today));
    }
}
