package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.domain.DriverPosition;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record PositionResponse(double latitude, double longitude, Instant reportedAt) {

    static @Nullable PositionResponse from(@Nullable DriverPosition position) {
        return position == null
            ? null
            : new PositionResponse(position.point().latitude(), position.point().longitude(), position.reportedAt());
    }
}
