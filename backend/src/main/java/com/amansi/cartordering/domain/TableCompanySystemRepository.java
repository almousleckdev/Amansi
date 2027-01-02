package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface TableCompanySystemRepository {

    Optional<TableVisit> openVisitAt(UUID tableId);

    int countPresent(UUID visitId);

    List<UUID> presentCustomers(UUID visitId);

    Map<UUID, TableCompany> ofVisits(Collection<UUID> visitIds, Instant now);
}
