package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.OpeningHours;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.Positive;

import java.util.List;

public record CreateLocationRequest(
    @NotBlank String name,
    @NotBlank String address,
    @NotBlank String city,
    @NotBlank String province,
    double latitude,
    double longitude,
    @Positive int deliveryRadiusMeters,
    @NotEmpty @Valid List<OpeningHoursRequest> openingHours) {

    public OpeningHours toOpeningHours() {
        return new OpeningHours(openingHours.stream().map(OpeningHoursRequest::toDomain).toList());
    }
}
