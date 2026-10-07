package com.amansi.deliverydispatch.infrastructure;

import com.amansi.deliverydispatch.domain.RoadRoute;
import java.time.Instant;
import java.util.Optional;

record CachedRoutePlannerEntry(Optional<RoadRoute> route, Instant expiresAt) {
}
