package com.amansi.driveridentity.application;

import com.amansi.driveridentity.domain.DriverDuplicateRepository;
import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.platform.api.ConflictException;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class DriverDuplicateCheck {

    private final DriverDuplicateRepository duplicates;

    DriverDuplicateCheck(DriverDuplicateRepository duplicates) {
        this.duplicates = duplicates;
    }

    void requireUnused(DriverProfile profile) {
        var nationalId = profile.documents().nationalIdNumber();
        if (nationalId != null && duplicates.nationalIdUsedByAnother(profile.driverAccountId(), nationalId)) {
            throw new ConflictException(
                "this national ID number is already used by another rider", "DRIVER_NATIONAL_ID_TAKEN", Map.of());
        }
        var vehicle = profile.vehicleDetails();
        if (vehicle == null || !vehicle.requiresRegistration() || vehicle.plateNumber() == null) {
            return;
        }
        if (duplicates.plateUsedByAnother(profile.driverAccountId(), vehicle.plateNumber())) {
            throw new ConflictException(
                "this plate number is already used by another rider", "DRIVER_PLATE_TAKEN", Map.of());
        }
    }
}
