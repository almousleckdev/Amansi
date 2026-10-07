package com.amansi.deliverydispatch.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.Set;
import java.util.UUID;

public interface DeliveryAssignmentRepository {

    void open(UUID deliveryTaskId, UUID driverId, Instant now);

    void close(UUID deliveryTaskId, AssignmentOutcome outcome, @Nullable String releaseReason, Instant now);

    DeliveredTotals deliveredBetween(UUID driverId, Instant from, Instant to);

    int removeFromHistory(UUID deliveryTaskId, UUID driverId, Instant now);

    boolean hasOpenAssignment(UUID deliveryTaskId, UUID driverId);

    Page<DriverHistoryEntry> historyOf(UUID driverId, Set<AssignmentOutcome> outcomes, PageRequest pageRequest);
}
