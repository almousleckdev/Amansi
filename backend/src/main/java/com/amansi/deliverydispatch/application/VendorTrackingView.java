package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import com.amansi.deliverydispatch.domain.DriverPosition;
import org.jspecify.annotations.Nullable;

public record VendorTrackingView(
    DeliveryTask task, @Nullable String driverFirstName, @Nullable DriverPosition riderPosition) {
}
