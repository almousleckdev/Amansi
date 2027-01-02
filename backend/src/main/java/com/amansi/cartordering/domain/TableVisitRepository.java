package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

public interface TableVisitRepository {

    boolean open(TableVisit visit);

    Optional<TableVisit> find(UUID visitId);

    List<TableVisit> ofIds(Collection<UUID> visitIds);

    Optional<TableVisit> lock(UUID visitId);

    Optional<TableVisit> findOpenOfCustomer(UUID customerId, UUID locationId);

    List<TableVisit> openOfCustomer(UUID customerId);

    Page<TableVisit> ofCustomer(UUID customerId, PageRequest pageRequest);

    List<TableVisit> openAt(UUID locationId);

    Page<TableVisit> closedOfBusiness(@Nullable TableVisitOutcome outcome, PageRequest pageRequest);

    boolean isOpenAtTable(UUID tableId);

    void askForCash(UUID visitId, Instant now);

    void forgetCashRequest(UUID visitId);

    void growParty(UUID visitId, int people);

    void close(TableVisit visit);
}
