package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TableOrderSystemRepository {

    Optional<PlacedTableOrder> find(UUID orderId);

    List<UUID> expireUnanswered(Instant waitingSinceBefore, Instant now);

    int closeVisitsWithoutOrders(Instant quietSince, Instant now);

    void closeVisitWithoutOrders(UUID tableId, Instant now);
}
