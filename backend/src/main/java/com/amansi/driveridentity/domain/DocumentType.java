package com.amansi.driveridentity.domain;

public enum DocumentType {
    PROFILE_PHOTO,
    NATIONAL_ID_FRONT,
    NATIONAL_ID_BACK,
    LICENSE_FRONT,
    LICENSE_BACK,
    VEHICLE_REGISTRATION,
    COMMERCIAL_PERMIT,
    INSURANCE;

    public boolean renewable() {
        return this == LICENSE_FRONT || this == LICENSE_BACK || this == VEHICLE_REGISTRATION
            || this == COMMERCIAL_PERMIT || this == INSURANCE;
    }

    public boolean sensitive() {
        return this != PROFILE_PHOTO;
    }
}
