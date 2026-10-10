package com.amansi.booking.domain;

import java.util.UUID;

public interface BookingCustomerActivityReader {
    boolean hasOpenWork(UUID customerId);
}
