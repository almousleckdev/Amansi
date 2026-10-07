package com.amansi.cartordering.interfaces;

import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;

public record ExpectedTotal(@NotNull Long amountMinorUnits, @NotBlank String currency) {

    Money toMoney() {
        try {
            return Money.of(amountMinorUnits, CurrencyCode.valueOf(currency));
        } catch (IllegalArgumentException unknown) {
            throw new IllegalArgumentException("unsupported currency");
        }
    }
}
