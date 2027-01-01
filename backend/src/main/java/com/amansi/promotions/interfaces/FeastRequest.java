package com.amansi.promotions.interfaces;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.jspecify.annotations.Nullable;

import java.time.LocalDate;

public record FeastRequest(@NotBlank @Size(max = 60) String name, @Nullable LocalDate startsOn, @Nullable LocalDate endsOn) {
}
