package com.amansi.driveridentity.interfaces;

import com.amansi.driveridentity.domain.DriverApplicantDetails;
import com.amansi.driveridentity.domain.DriverPersonalInfo;
import com.amansi.driveridentity.domain.Gender;
import com.amansi.driveridentity.domain.WorkType;
import jakarta.validation.constraints.NotBlank;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record UpdatePersonalInfoRequest(
    @NotBlank String firstName,
    @NotBlank String lastName,
    @Nullable String province,
    @NotBlank String city,
    @Nullable LocalDate dateOfBirth,
    @Nullable WorkType workType,
    @Nullable Gender gender) {

    DriverPersonalInfo toPersonalInfo() {
        return new DriverPersonalInfo(firstName, lastName, province == null || province.isBlank() ? null : province, city);
    }

    @Nullable DriverApplicantDetails toApplicantDetails() {
        return dateOfBirth == null ? null : new DriverApplicantDetails(dateOfBirth, workType, gender);
    }
}
