package com.amansi.chat.domain;

import java.util.Optional;
import java.util.UUID;

public interface BookingChatContextProvider {

    Optional<BookingChatContext> of(UUID bookingId);

    Optional<BookingChatContext> nextOpenBetween(UUID customerId, UUID businessId);
}
