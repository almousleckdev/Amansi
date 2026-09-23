package com.amansi.catalog.interfaces;

import com.amansi.catalog.domain.Option;

import java.util.UUID;

public record OptionResponse(UUID id, String name, MoneyResponse priceDelta, int displayOrder) {

    public static OptionResponse from(Option option) {
        return new OptionResponse(
            option.id(), option.name(), MoneyResponse.from(option.priceDelta()), option.displayOrder());
    }
}
