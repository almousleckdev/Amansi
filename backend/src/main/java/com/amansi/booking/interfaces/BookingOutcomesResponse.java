package com.amansi.booking.interfaces;

import com.amansi.booking.domain.BookingOutcomes;

public record BookingOutcomesResponse(long people, long arrived, long cancelled, long missed) {

    static BookingOutcomesResponse of(BookingOutcomes outcomes) {
        return new BookingOutcomesResponse(
            outcomes.people(), outcomes.arrived(), outcomes.cancelled(), outcomes.missed());
    }
}
