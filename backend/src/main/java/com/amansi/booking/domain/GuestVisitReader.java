package com.amansi.booking.domain;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

public interface GuestVisitReader {

    Map<UUID, Integer> visitsBefore(Collection<UUID> bookingIds);
}
