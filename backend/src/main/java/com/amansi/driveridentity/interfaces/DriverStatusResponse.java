package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverStatusView;
import org.jspecify.annotations.Nullable;

public record DriverStatusResponse(String status, @Nullable String statusReason, boolean canResubmit) {

    public static DriverStatusResponse from(DriverStatusView view) {
        return new DriverStatusResponse(view.status().name(), view.statusReason(), view.canResubmit());
    }
}
