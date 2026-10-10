package com.amansi.booking.domain;

import java.util.UUID;

public interface BookingBusinessActivityReader {
    boolean hasOpenWork(UUID businessId);
}
