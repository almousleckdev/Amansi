package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface GuestVisitReader {

    Map<UUID, Integer> visitsBefore(Collection<UUID> bookingIds);

    Map<UUID, Integer> visitsOf(Collection<UUID> customerIds);

    int missedBy(UUID customerId, Instant start);
}
