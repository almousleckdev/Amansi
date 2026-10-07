package com.amansi.booking.domain;

import com.amansi.sharedkernel.Money;
import java.util.UUID;

public record ChosenOption(UUID optionId, String name, Money priceDelta) {
}
