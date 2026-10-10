package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.application.StartedTip;
import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record StartTipResponse(
    UUID tipId, String status, MoneyResponse amount, String clientSecret, @Nullable String publishableKey) {

    static StartTipResponse from(StartedTip started, @Nullable String publishableKey) {
        return new StartTipResponse(
            started.tipId(), started.status().name(), MoneyResponse.from(started.amount()), started.clientSecret(),
            publishableKey);
    }
}
