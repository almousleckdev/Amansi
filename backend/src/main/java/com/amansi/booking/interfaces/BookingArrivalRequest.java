package com.amansi.booking.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record BookingArrivalRequest(@NotBlank @Size(max = 64) String tableCode) {
}
