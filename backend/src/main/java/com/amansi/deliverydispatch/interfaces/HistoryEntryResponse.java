package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.DriverHistoryView;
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
    LegResponse delivery,
    Instant assignedAt,
    @Nullable Instant endedAt) {

    static HistoryEntryResponse from(DriverHistoryView view) {
        var entry = view.entry();
        var task = entry.task();
        return new HistoryEntryResponse(
            task.id(), task.orderReference(), entry.outcome().name(), entry.releaseReason(), task.pickup().name(),
            task.dropoff().landmark(), task.itemCount(), task.driverEarning(), LegResponse.from(view.delivery()), entry.assignedAt(), entry.endedAt());
    }
}
