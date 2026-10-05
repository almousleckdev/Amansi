package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import org.jspecify.annotations.Nullable;

import java.util.Objects;
import java.util.stream.Collectors;
import java.util.stream.Stream;

public record DropoffResponse(
    String landmark, String address, @Nullable String note, @Nullable String recipientName,
    @Nullable String recipientPhone, double latitude, double longitude) {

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
