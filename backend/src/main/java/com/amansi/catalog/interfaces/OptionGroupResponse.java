package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.OptionGroup;

import java.util.List;
import java.util.UUID;

public record OptionGroupResponse(
    UUID id, String name, boolean required, int minSelections, int maxSelections, int displayOrder,
    List<OptionResponse> options) {

    public static OptionGroupResponse from(OptionGroup optionGroup) {
        return new OptionGroupResponse(
            optionGroup.id(), optionGroup.name(), optionGroup.required(), optionGroup.minSelections(),
            optionGroup.maxSelections(), optionGroup.displayOrder(),
            optionGroup.options().stream().map(OptionResponse::from).toList());
    }
}
