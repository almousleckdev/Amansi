package com.amansi.paymentscommission.interfaces;

import jakarta.validation.constraints.Positive;

public record TipRequest(@Positive long amountMinorUnits) {
}
