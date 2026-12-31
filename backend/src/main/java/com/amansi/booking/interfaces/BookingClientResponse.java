package com.amansi.booking.interfaces;

import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

public record BookingClientResponse(@Nullable String name, @Nullable String avatarUrl) {

    static BookingClientResponse from(CustomerSummary customer) {
        return new BookingClientResponse(customer.name(), customer.avatarUrl());
    }
}
