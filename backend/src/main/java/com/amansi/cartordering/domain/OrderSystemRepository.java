package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface OrderSystemRepository {

    boolean markPaid(UUID orderId, Instant now);

    boolean markDelivered(UUID orderId, Instant now);

    Optional<OrderStatus> statusOf(UUID orderId);

    int expireUnpaid(Instant placedBefore, Instant now);

    int expireUnansweredPaid(Instant paidBefore, Instant now);

    Set<UUID> closedWithoutFulfilmentAmong(Set<UUID> orderIds);
}
