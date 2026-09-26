package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record OrderLineOption(UUID optionId, String optionName, Money priceDelta) {
}
