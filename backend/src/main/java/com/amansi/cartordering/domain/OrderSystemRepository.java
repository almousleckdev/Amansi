package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface OrderSystemRepository {

    boolean markPaid(UUID orderId, Instant now);

    Optional<OrderStatus> statusOf(UUID orderId);

    int expireUnpaid(Instant placedBefore, Instant now);

    Set<UUID> cancelledAmong(Set<UUID> orderIds);
}
