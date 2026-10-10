package com.amansi.booking.application;

import com.amansi.customeridentity.application.CustomerAccountDeletionRequested;
import com.amansi.booking.domain.BookingCustomerActivityReader;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class BookingCustomerDeletionGuard {

    private static final String BLOCKED_MESSAGE = "the account cannot be deleted while work is still open";

    private final BookingCustomerActivityReader activity;

    BookingCustomerDeletionGuard(BookingCustomerActivityReader activity) {
        this.activity = activity;
    }

    @EventListener
    void on(CustomerAccountDeletionRequested event) {
        if (activity.hasOpenWork(event.customerId())) {
            throw new ConflictException(BLOCKED_MESSAGE, "ACCOUNT_DELETION_BLOCKED_OPEN_BOOKINGS", Map.of());
        }
    }
}
