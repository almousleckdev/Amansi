package com.amansi.paymentscommission.interfaces;

import com.amansi.sharedkernel.Money;

public record MoneyResponse(long amountMinorUnits, String currency) {

    static MoneyResponse from(Money money) {
        return new MoneyResponse(money.amountMinorUnits(), money.currency().name());
    }
}
