package com.amansi.booking.application;

import com.amansi.vendormanagement.application.VendorBusinessClosureRequested;
import com.amansi.booking.domain.BookingBusinessActivityReader;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class BookingBusinessClosureGuard {

    private static final String BLOCKED_MESSAGE = "the business cannot be closed while work is still open";

    private final BookingBusinessActivityReader activity;

    BookingBusinessClosureGuard(BookingBusinessActivityReader activity) {
        this.activity = activity;
    }

    @EventListener
    void on(VendorBusinessClosureRequested event) {
        if (activity.hasOpenWork(event.businessId())) {
            throw new ConflictException(BLOCKED_MESSAGE, "ACCOUNT_DELETION_BLOCKED_BUSINESS_OPEN_BOOKINGS", Map.of());
        }
    }
}
