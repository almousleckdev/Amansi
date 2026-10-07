package com.amansi.storefront.interfaces;

import com.amansi.sharedkernel.Money;

public record StorefrontMenuPriceResponse(long amountMinorUnits, String currency) {

    static StorefrontMenuPriceResponse from(Money money) {
        return new StorefrontMenuPriceResponse(money.amountMinorUnits(), money.currency().name());
    }
}
