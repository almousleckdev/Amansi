package com.amansi.vendormanagement.domain;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface DiningTableRepository {

    List<DiningTable> findByLocation(UUID locationId);

    List<DiningTable> findByLocations(Collection<UUID> locationIds);

    List<DiningTable> findAll(Collection<UUID> ids);

    Optional<DiningTable> findById(UUID locationId, UUID tableId);

    Optional<DiningTable> findInUseByCode(TableCode code);

    void insert(List<DiningTable> tables);

    void update(DiningTable table);
}
