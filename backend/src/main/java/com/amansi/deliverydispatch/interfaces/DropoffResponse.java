package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import org.jspecify.annotations.Nullable;

import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public record DropoffResponse(
    String landmark, String address, @Nullable String note, @Nullable String recipientName,
    @Nullable String recipientPhone, double latitude, double longitude) {

    private static final double COARSE_GRID = 100.0;

    static DropoffResponse coarseFrom(DeliveryTask task) {
        var dropoff = task.dropoff();
        var area = Stream.of(dropoff.neighborhood(), dropoff.city())
            .filter(Objects::nonNull)
            .collect(Collectors.joining(", "));
        return new DropoffResponse(
            "", area, null, null, null, Math.round(dropoff.point().latitude() * COARSE_GRID) / COARSE_GRID,
            Math.round(dropoff.point().longitude() * COARSE_GRID) / COARSE_GRID);
    }

    static DropoffResponse from(DeliveryTask task) {
        var dropoff = task.dropoff();
        var address = Stream.of(dropoff.buildingDetails(), dropoff.street(), dropoff.neighborhood(), dropoff.city())
            .filter(Objects::nonNull)
            .collect(Collectors.joining(", "));
        return new DropoffResponse(
            dropoff.landmark(), address, dropoff.note(), dropoff.recipientName(), dropoff.recipientPhone(),
            dropoff.point().latitude(), dropoff.point().longitude());
    }
}
