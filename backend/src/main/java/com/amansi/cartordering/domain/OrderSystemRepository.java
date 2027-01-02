package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface OrderSystemRepository {

    boolean markPaid(UUID orderId, Instant now);

    boolean markDelivered(UUID orderId, Instant now);

    Optional<OrderStatus> statusOf(UUID orderId);

    boolean isWaitingForAnswer(UUID orderId);

    Optional<PlacedOrderIdentity> identityOf(UUID orderId);

    Optional<PaidFood> paidFoodOf(UUID orderId);

    Optional<Instant> estimatedReadyAt(UUID orderId);

    List<UUID> expireUnpaid(Instant placedBefore, Instant now);

    List<UUID> expireUnansweredPaid(Instant paidBefore, Instant now);

    Map<UUID, Instant> waitingSince(Set<UUID> orderIds);

    Set<UUID> closedWithoutFulfilmentAmong(Set<UUID> orderIds);
}
