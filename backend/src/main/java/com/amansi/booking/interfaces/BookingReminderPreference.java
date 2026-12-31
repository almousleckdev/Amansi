package com.amansi.booking.interfaces;

import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record BookingReminderPreference(@NotNull @Nullable Boolean enabled) {
}
