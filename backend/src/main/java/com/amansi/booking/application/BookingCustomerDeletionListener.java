package com.amansi.booking.application;

import com.amansi.customeridentity.application.CustomerAccountDeleted;
import com.amansi.booking.domain.BookingCustomerDataEraser;
import org.springframework.modulith.events.ApplicationModuleListener;
import org.springframework.stereotype.Component;

@Component
class BookingCustomerDeletionListener {

    private final BookingCustomerDataEraser eraser;

    BookingCustomerDeletionListener(BookingCustomerDataEraser eraser) {
        this.eraser = eraser;
    }

    @ApplicationModuleListener
    void on(CustomerAccountDeleted event) {
        eraser.eraseFor(event.customerId());
    }
}
