package com.amansi.booking.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.UUID;

public interface PartyRequestRepository {

    void lockCustomer(UUID customerId);

    int countOpen();

    void insert(PartyRequest party);

    Optional<PartyRequest> findById(UUID id);

    Optional<PartyRequest> findForUpdate(UUID id);

    void update(PartyRequest party);

    Page<PartyRequest> list(PartyView view, PageRequest pageRequest);
}
