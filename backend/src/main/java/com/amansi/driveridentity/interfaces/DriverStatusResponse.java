package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.application.DriverAuthenticationService.DriverStatusView;
import org.jspecify.annotations.Nullable;

public record DriverStatusResponse(String status, @Nullable String rejectionReason) {

    public static DriverStatusResponse from(DriverStatusView view) {
        return new DriverStatusResponse(view.status().name(), view.rejectionReason());
    }
}
