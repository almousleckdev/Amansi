package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.OpeningHours;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;

import java.util.List;

public record UpdateOpeningHoursRequest(@NotEmpty @Valid List<OpeningHoursRequest> openingHours) {

    public OpeningHours toOpeningHours() {
        return new OpeningHours(openingHours.stream().map(OpeningHoursRequest::toDomain).toList());
    }
}
