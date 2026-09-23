package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.Option;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

public record OptionRequest(
    @NotBlank String name, @Valid @NotNull MoneyRequest priceDelta, @PositiveOrZero int displayOrder) {

    public Option toDomain() {
        return Option.create(name, priceDelta.toDomain(), displayOrder);
    }
}
