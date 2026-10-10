package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.TipStatus;
import com.amansi.sharedkernel.Money;

import java.util.UUID;

public record StartedTip(UUID tipId, TipStatus status, Money amount, String clientSecret) {
}
