package com.amansi.paymentscommission.interfaces;

import com.amansi.paymentscommission.domain.PaymentStatus;
import org.jspecify.annotations.Nullable;

import java.util.Arrays;
import java.util.EnumSet;
import java.util.Set;

final class PaymentStatusFilter {

    private PaymentStatusFilter() {
    }

    static Set<PaymentStatus> parse(@Nullable String status) {
        var statuses = EnumSet.noneOf(PaymentStatus.class);
        if (status == null || status.isBlank()) {
            return statuses;
        }
        try {
            Arrays.stream(status.split(",")).map(String::trim).map(PaymentStatus::valueOf).forEach(statuses::add);
            return statuses;
        } catch (IllegalArgumentException unknown) {
            throw new IllegalArgumentException("unknown payment status");
        }
    }
}
