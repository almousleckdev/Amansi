package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface PublicLocationReader {

    Page<PublicLocationSnapshot> findPage(
            @Nullable GeoPoint pin, PageRequest pageRequest, @Nullable Set<UUID> categoryIds);

    Optional<PublicLocationSnapshot> findById(UUID locationId, @Nullable GeoPoint pin);
}
