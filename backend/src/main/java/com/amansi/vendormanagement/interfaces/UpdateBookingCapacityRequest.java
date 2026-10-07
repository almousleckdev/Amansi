package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Location;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;

public record UpdateBookingCapacityRequest(
    @Min(0) @Max(Location.MAX_BOOKING_CAPACITY) int capacityPerSlot) {
}
