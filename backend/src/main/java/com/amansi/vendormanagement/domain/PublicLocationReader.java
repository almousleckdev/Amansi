package com.amansi.vendormanagement.domain;

import java.util.Map;
import java.time.Instant;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface PublicLocationReader {

    Page<PublicLocationSnapshot> findPage(
            @Nullable GeoPoint pin, int radiusMeters, PageRequest pageRequest, @Nullable Set<UUID> categoryIds);

    List<PublicLocationSnapshot> findApprovedAfter(GeoPoint pin, int radiusMeters, Instant approvedAfter, int limit);

    Map<UUID, List<UUID>> categoryIdsOf(Collection<UUID> businessIds);

    List<PublicLocationSnapshot> findOfBusinesses(Collection<UUID> businessIds, @Nullable GeoPoint pin);

    Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin);
}
