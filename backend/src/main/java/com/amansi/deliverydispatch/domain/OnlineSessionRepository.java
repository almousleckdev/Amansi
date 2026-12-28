package com.amansi.deliverydispatch.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface OnlineSessionRepository {

    void openIfNone(UUID driverId, Instant now);

    boolean closeOpen(UUID driverId, Instant endedAt);

    List<UUID> driversWithOpenSession();

    long onlineSecondsBetween(UUID driverId, Instant from, Instant to);
}
