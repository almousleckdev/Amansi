package com.amansi.paymentscommission.application;

import com.amansi.driveridentity.application.DriverAccountDeletionRequested;
import com.amansi.paymentscommission.domain.DriverBalanceRepository;
import com.amansi.paymentscommission.domain.WithdrawalPolicy;
import com.amansi.platform.api.ConflictException;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class PaymentsDriverDeletionGuard {

    private static final String BLOCKED_MESSAGE = "the account cannot be deleted while earnings are waiting to be paid out";

    private final DriverBalanceRepository balances;
    private final WithdrawalPolicy policy;

    PaymentsDriverDeletionGuard(DriverBalanceRepository balances, WithdrawalPolicy policy) {
        this.balances = balances;
        this.policy = policy;
    }

    @EventListener
    void on(DriverAccountDeletionRequested event) {
        var balance = balances.balanceOf(event.driverId());
        if (balance.pendingMinorUnits() > 0 || balance.availableMinorUnits() >= policy.minimumMinorUnits()) {
            throw new ConflictException(BLOCKED_MESSAGE, "ACCOUNT_DELETION_BLOCKED_UNPAID_EARNINGS", Map.of());
        }
    }
}
