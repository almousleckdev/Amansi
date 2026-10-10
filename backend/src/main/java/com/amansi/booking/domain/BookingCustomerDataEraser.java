package com.amansi.booking.domain;

import java.util.UUID;

public interface BookingCustomerDataEraser {
    void eraseFor(UUID customerId);
}
