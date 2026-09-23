package com.amansi.catalog.interfaces;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;

public record UpdatePriceRequest(@Valid @NotNull MoneyRequest price) {
}
