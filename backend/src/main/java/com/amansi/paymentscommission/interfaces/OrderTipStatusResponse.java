package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.OrderTipStatus;
import com.amansi.paymentscommission.domain.TipPolicy;
import org.jspecify.annotations.Nullable;

import java.time.Instant;

public record OrderTipStatusResponse(
    boolean canTip,
    @Nullable String reason,
    @Nullable Instant expiresAt,
    @Nullable TipResponse tip,
    long minAmountMinorUnits,
    long maxAmountMinorUnits,
    String currency) {

    static OrderTipStatusResponse from(OrderTipStatus status) {
        var eligibility = status.eligibility();
        return new OrderTipStatusResponse(
            eligibility.canTip(), eligibility.reason(), eligibility.expiresAt(),
            status.tip() == null ? null : TipResponse.from(status.tip()), TipPolicy.MIN_MINOR_UNITS,
            TipPolicy.MAX_MINOR_UNITS, TipPolicy.CURRENCY.name());
    }
}
