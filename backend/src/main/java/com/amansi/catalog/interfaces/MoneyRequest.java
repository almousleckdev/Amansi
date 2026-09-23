package com.amansi.catalog.interfaces;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;

public record MoneyRequest(@PositiveOrZero long amountMinorUnits, @NotNull CurrencyCode currency) {

    public Money toDomain() {
        return Money.of(amountMinorUnits, currency);
    }
}
