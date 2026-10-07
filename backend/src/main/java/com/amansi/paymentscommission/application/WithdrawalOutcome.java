package com.amansi.paymentscommission.application;

import org.springframework.modulith.NamedInterface;

@NamedInterface
public enum WithdrawalOutcome {
    PAID,
    REJECTED
}
