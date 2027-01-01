package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TableOrderRepository {

    boolean insert(TableOrder order, UUID requestId);

    Optional<TableOrder> find(UUID orderId);

    Optional<TableOrder> findByRequestId(UUID customerId, UUID requestId);

    List<TableOrder> ofVisits(Collection<UUID> visitIds);

    List<TableOrder> inProgress();

    boolean update(TableOrder order, TableOrderStatus expectedStatus);

    void markCollected(Collection<UUID> orderIds, Instant collectedAt);

    void markNotCollected(Collection<UUID> orderIds, Instant now);
}
