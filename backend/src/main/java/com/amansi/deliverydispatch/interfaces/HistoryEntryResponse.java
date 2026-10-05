package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DriverHistoryEntry;
import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public record HistoryEntryResponse(
    UUID deliveryId,
    String orderReference,
    String outcome,
    @Nullable String releaseReason,
    String pickupName,
    String dropoffLandmark,
    int itemCount,
    Money driverEarning,
    Instant assignedAt,
    @Nullable Instant endedAt) {

    static HistoryEntryResponse from(DriverHistoryEntry entry) {
        var task = entry.task();
        return new HistoryEntryResponse(
            task.id(), task.orderReference(), entry.outcome().name(), entry.releaseReason(), task.pickup().name(),
            task.dropoff().landmark(), task.itemCount(), task.driverEarning(), entry.assignedAt(), entry.endedAt());
    }
}
