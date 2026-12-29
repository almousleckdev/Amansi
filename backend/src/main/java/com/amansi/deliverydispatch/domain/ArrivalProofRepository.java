package com.amansi.deliverydispatch.domain;

import java.util.Optional;
import java.util.UUID;

public interface ArrivalProofRepository {

    void save(ArrivalProof proof);

    Optional<ArrivalProof> findByTaskId(UUID deliveryTaskId);
}
