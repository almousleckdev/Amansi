package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface GuestVisitsRepository {

    Page<GuestVisits> since(Instant start, Instant recentStart, int fewestRecentVisits, PageRequest pageRequest);

    Optional<GuestVisits> of(UUID customerId, Instant start);

    Optional<String> favouriteDishOf(UUID customerId, Instant start);
}
