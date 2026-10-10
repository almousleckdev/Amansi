package com.amansi.footprint.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.UUID;

public interface FootprintRepository {

    void recordKeepingNewest(FootprintVisit visit, int maxVisits);

    boolean remove(UUID customerId, UUID businessId);

    void clear(UUID customerId);

    Page<FootprintVisit> pageOf(UUID customerId, PageRequest pageRequest);
}
