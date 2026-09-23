package com.amansi.catalog.interfaces;

import com.amansi.sharedkernel.Money;

public record MoneyResponse(long amountMinorUnits, String currency) {

    public static MoneyResponse from(Money money) {
        return new MoneyResponse(money.amountMinorUnits(), money.currency().name());
    }
}
