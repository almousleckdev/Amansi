package com.amansi.paymentscommission.domain;

import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TipSystemRepository {

    Optional<Tip> findByProviderReferenceForUpdate(String reference);

    Optional<Tip> findByIdForUpdate(UUID id);

    void save(Tip tip);

    List<Tip> findPendingCreatedBefore(Instant createdBefore, int limit);
}
