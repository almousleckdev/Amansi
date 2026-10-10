package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.CurrencyCode;

import java.time.Duration;

public final class TipPolicy {

    public static final CurrencyCode CURRENCY = CurrencyCode.XOF;
    public static final long MIN_MINOR_UNITS = 500;
    public static final long MAX_MINOR_UNITS = 50_000;
    public static final Duration WINDOW = Duration.ofHours(24);

    private TipPolicy() {
    }
}
