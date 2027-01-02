package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.GuestVisits;
import com.amansi.cartordering.domain.GuestVisitsRepository;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class GuestVisitsQuery {

    private final GuestVisitsRepository visits;

    GuestVisitsQuery(GuestVisitsRepository visits) {
        this.visits = visits;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Page<GuestVisits> since(Instant start, Instant recentStart, int fewestRecentVisits, PageRequest pageRequest) {
        return visits.since(start, recentStart, fewestRecentVisits, pageRequest);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Optional<GuestVisits> of(UUID customerId, Instant start) {
        return visits.of(customerId, start);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Optional<String> favouriteDishOf(UUID customerId, Instant start) {
        return visits.favouriteDishOf(customerId, start);
    }
}
