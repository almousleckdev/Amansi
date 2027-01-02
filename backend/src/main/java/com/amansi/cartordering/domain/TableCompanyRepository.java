package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

public interface TableCompanyRepository {

    Map<UUID, TableCompany> ofVisits(Collection<UUID> visitIds, Instant now);

    Optional<TablePerson> present(UUID visitId, UUID customerId);

    Optional<TablePerson> findPerson(UUID visitId, UUID personId);

    boolean seat(TablePerson person);

    void leave(UUID personId, Instant now);

    void askForCash(UUID personId, Instant now);

    void forgetCashRequest(UUID personId);

    List<TableJoinRequest> requestsOf(UUID visitId, UUID customerId);

    Optional<TableJoinRequest> findRequest(UUID requestId);

    boolean insert(TableJoinRequest request);

    void answer(TableJoinRequest request, UUID answeredBy, Instant now);

    void closeWaiting(UUID visitId, UUID customerId, Instant now);

    Optional<TableCall> latestCall(UUID visitId);

    boolean insert(TableCall call);

    boolean answerCall(UUID visitId, UUID callId, UUID staffAccountId, Instant now);
}
