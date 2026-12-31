package com.amansi.booking.application;

import com.amansi.booking.domain.BookingHorizon;
import com.amansi.booking.domain.BookingPolicy;
import com.amansi.vendormanagement.application.BookableLocation;
import org.springframework.stereotype.Component;

@Component
class BookingPolicies {

    private final BookingHorizon horizon;

    BookingPolicies(BookingHorizon horizon) {
        this.horizon = horizon;
    }

    BookingPolicy of(BookableLocation location) {
        return new BookingPolicy(location.minNotice(), horizon.farthest(), location.largestParty(), location.visit());
    }
}
