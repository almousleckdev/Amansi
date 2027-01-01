package com.amansi.chat.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public record BookingChatContext(
    UUID bookingId, UUID customerId, UUID businessId, Instant startsAt, int partySize, boolean accepted,
    List<Integer> tables, boolean open) {
}
