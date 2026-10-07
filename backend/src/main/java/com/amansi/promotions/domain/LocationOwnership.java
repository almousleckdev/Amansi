package com.amansi.promotions.domain;

import java.util.Collection;
import java.util.UUID;

public interface LocationOwnership {

    boolean allBelongTo(UUID businessId, Collection<UUID> locationIds);

    java.util.Optional<UUID> businessOf(UUID locationId);

    java.util.Map<UUID, UUID> businessesOf(Collection<UUID> locationIds);
}
