package com.amansi.deliverydispatch.application;

import com.amansi.deliverydispatch.domain.DeliveryTask;
import org.jspecify.annotations.Nullable;

public record VendorDeliveryView(DeliveryTask task, @Nullable String driverFirstName) {
}
