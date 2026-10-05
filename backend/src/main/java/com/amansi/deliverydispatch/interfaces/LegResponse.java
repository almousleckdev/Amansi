package com.amansi.deliverydispatch.interfaces;

import com.amansi.deliverydispatch.application.TravelLeg;
import org.jspecify.annotations.Nullable;

public record LegResponse(long distanceMeters, int minutes) {

    static @Nullable LegResponse from(@Nullable TravelLeg leg) {
        return leg == null ? null : new LegResponse(leg.distanceMeters(), leg.minutes());
    }
}
