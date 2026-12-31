package com.amansi.booking.application;

import com.amansi.booking.domain.AddedGuest;
import com.amansi.booking.domain.AddedGuestEraser;
import org.springframework.stereotype.Service;

import java.time.Clock;

@Service
public class AddedGuestErasureService {

    private final AddedGuestEraser eraser;
    private final Clock clock;

    public AddedGuestErasureService(AddedGuestEraser eraser, Clock clock) {
        this.eraser = eraser;
        this.clock = clock;
    }

    public int eraseDue() {
        return eraser.eraseBookedUntil(clock.instant().minus(AddedGuest.DETAILS_KEPT_FOR));
    }
}
