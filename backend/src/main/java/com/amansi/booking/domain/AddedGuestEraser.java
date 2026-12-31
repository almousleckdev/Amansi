package com.amansi.booking.domain;

import java.time.Instant;

public interface AddedGuestEraser {

    int eraseBookedUntil(Instant moment);
}
