package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface CashRepository {

    void insert(CashCollection collection);

    void insert(CashCollection collection, CashReversal reversal);

    Optional<CashCollection> findByRequestId(UUID visitId, UUID requestId);

    List<CashCollection> ofVisits(Collection<UUID> visitIds);

    CashFigures figures(Instant start, Instant endExclusive);
}
