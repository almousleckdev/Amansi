package com.amansi.vendormanagement.interfaces;

import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record SaveDiningTableRequest(@NotNull Integer number, @NotNull Integer seats, @Nullable String area) {
}
