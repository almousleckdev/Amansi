package com.amansi.cartordering.interfaces;

import com.amansi.sharedkernel.Money;
import org.jspecify.annotations.Nullable;

public record CartPriceResponse(long amountMinorUnits, String currency) {

    static @Nullable CartPriceResponse from(@Nullable Money money) {
        return money == null ? null : new CartPriceResponse(money.amountMinorUnits(), money.currency().name());
    }
}
