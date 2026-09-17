package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverAccountStatus;

public record DriverStatusResponse(String status) {

    public static DriverStatusResponse from(DriverAccountStatus status) {
        return new DriverStatusResponse(status.name());
    }
}
