package com.amansi.booking.domain;

import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.List;

public record PartyWish(
    Instant startsAt, int partySize, Occasion occasion, @Nullable String message, PhoneNumber contactPhone,
    List<BookingExtra> extras) {

    public static final int MAX_MESSAGE_LENGTH = 500;

    public PartyWish {
        message = message == null || message.isBlank() ? null : message.strip();
        if (message != null && message.length() > MAX_MESSAGE_LENGTH) {
            throw new IllegalArgumentException("the message is at most " + MAX_MESSAGE_LENGTH + " characters");
        }
        extras = List.copyOf(extras);
    }
}
