package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DriverPosition;
import com.amansi.driveridentity.domain.DriverAvailability;
import org.jspecify.annotations.Nullable;

public record DriverPresenceView(
    DriverAvailability availability, boolean reachable, @Nullable DriverPosition position) {
}
