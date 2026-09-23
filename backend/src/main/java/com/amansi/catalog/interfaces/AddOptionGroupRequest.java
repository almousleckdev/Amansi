package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.OptionGroup;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

import java.util.List;

public record AddOptionGroupRequest(
    @NotBlank String name,
    boolean required,
    @PositiveOrZero int minSelections,
    @PositiveOrZero int maxSelections,
    @PositiveOrZero int displayOrder,
    @Valid @NotNull List<OptionRequest> options) {

    public OptionGroup toDomain() {
        var optionGroup = OptionGroup.create(name, required, minSelections, maxSelections, displayOrder);
        options.forEach(option -> optionGroup.addOption(option.toDomain()));
        return optionGroup;
    }
}
