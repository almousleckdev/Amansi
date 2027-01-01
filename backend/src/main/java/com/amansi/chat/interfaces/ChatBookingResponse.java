package com.amansi.chat.interfaces;

import com.amansi.chat.domain.BookingChatContext;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record ChatBookingResponse(UUID id, Instant startsAt, int partySize, boolean accepted, List<Integer> tables) {

    static ChatBookingResponse from(BookingChatContext booking) {
        return new ChatBookingResponse(
            booking.bookingId(), booking.startsAt(), booking.partySize(), booking.accepted(), booking.tables());
    }
}
