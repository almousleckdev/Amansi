package com.amansi.deliverydispatch.interfaces;

import com.amansi.driveridentity.application.DriverCard;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DriverSummaryResponse(
    UUID id, String name, @Nullable String phoneNumber, @Nullable String vehicleType, @Nullable String plateNumber,
    @Nullable String photoUrl) {

    static @Nullable DriverSummaryResponse from(@Nullable DriverCard card, ContactNumbers numbers) {
        return card == null
            ? null
            : new DriverSummaryResponse(
                card.driverId(), card.fullName(), numbers.shown(card.phoneNumber()),
                card.vehicleType() == null ? null : card.vehicleType().name(), card.plateNumber(),
                card.profilePhotoUrl());
    }
}
