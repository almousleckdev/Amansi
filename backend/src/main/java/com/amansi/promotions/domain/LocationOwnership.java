package com.amansi.promotions.domain;

import java.util.Collection;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface LocationOwnership {

    boolean allBelongTo(UUID businessId, Collection<UUID> locationIds);

    Optional<UUID> businessOf(UUID locationId);

    Map<UUID, UUID> businessesOf(Collection<UUID> locationIds);
}
