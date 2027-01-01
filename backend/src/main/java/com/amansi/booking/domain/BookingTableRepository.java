package com.amansi.booking.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

public interface BookingTableRepository {

    void hold(Booking booking, Set<UUID> tableIds);

    void move(Booking booking, Set<UUID> tableIds, Instant movedAt);

    void free(UUID bookingId);

    void forget(UUID bookingId);

    Map<UUID, List<UUID>> tablesOf(Collection<UUID> bookingIds);

    Map<UUID, Instant> movesOf(Collection<UUID> bookingIds);

    List<TableBooking> comingAt(UUID tableId, Instant now);
}
