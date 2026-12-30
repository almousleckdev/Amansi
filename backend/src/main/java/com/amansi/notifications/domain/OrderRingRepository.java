package com.amansi.notifications.domain;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

public interface OrderRingRepository {

    void start(OrderRing ring, Instant nextRingAt);

    List<OrderRing> claimDue(Instant now, Instant nextRingAt, int limit);

    void stop(UUID orderId);
}
