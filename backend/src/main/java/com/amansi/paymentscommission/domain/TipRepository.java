package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;

public interface TipRepository {

    boolean insert(Tip tip);

    Optional<Tip> findCurrent(UUID orderId, UUID customerId);

    Page<Tip> pageOfCaptured(UUID customerId, PageRequest pageRequest);

    long tipsOfDriverBetween(UUID driverId, Instant from, Instant to);
}
