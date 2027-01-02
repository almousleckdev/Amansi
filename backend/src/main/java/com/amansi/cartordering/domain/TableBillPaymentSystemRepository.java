package com.amansi.cartordering.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface TableBillPaymentSystemRepository {

    Optional<PaidTableBill> markPaid(UUID billId, Instant now);

    Optional<UUID> visitOf(UUID billId);

    Set<UUID> cancelledAmong(Set<UUID> billIds);

    int cancelStartedBefore(Instant startedBefore, Instant now);
}
