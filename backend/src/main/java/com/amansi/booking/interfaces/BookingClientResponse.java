package com.amansi.booking.interfaces;

import com.amansi.customeridentity.application.CustomerSummary;
import org.jspecify.annotations.Nullable;

public record BookingClientResponse(@Nullable String name, @Nullable String avatarUrl, int earlierVisits) {

    static @Nullable BookingClientResponse from(@Nullable CustomerSummary customer, int earlierVisits) {
        return customer == null ? null : new BookingClientResponse(customer.name(), customer.avatarUrl(), earlierVisits);
    }
}
