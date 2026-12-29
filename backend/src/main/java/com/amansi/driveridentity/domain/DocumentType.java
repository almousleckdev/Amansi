package com.amansi.driveridentity.domain;

import org.jspecify.annotations.Nullable;

public enum DocumentType {
    PROFILE_PHOTO,
    NATIONAL_ID_FRONT,
    NATIONAL_ID_BACK,
    LICENSE_FRONT,
    LICENSE_BACK,
    VEHICLE_REGISTRATION,
    COMMERCIAL_PERMIT,
    INSURANCE,
    HEALTH_CERTIFICATE;

    public boolean renewable() {
        return this == LICENSE_FRONT || this == LICENSE_BACK || this == VEHICLE_REGISTRATION
            || this == COMMERCIAL_PERMIT || this == INSURANCE || this == HEALTH_CERTIFICATE;
    }

    public boolean requiredFor(@Nullable VehicleType vehicleType) {
        return switch (this) {
            case PROFILE_PHOTO, NATIONAL_ID_FRONT, NATIONAL_ID_BACK -> true;
            case LICENSE_FRONT, LICENSE_BACK -> vehicleType != VehicleType.BICYCLE;
            case VEHICLE_REGISTRATION -> vehicleType != null && vehicleType != VehicleType.BICYCLE;
            case COMMERCIAL_PERMIT, INSURANCE, HEALTH_CERTIFICATE -> false;
        };
    }

    public boolean sensitive() {
        return this != PROFILE_PHOTO;
    }
}
