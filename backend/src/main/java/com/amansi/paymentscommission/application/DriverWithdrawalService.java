package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.DriverBalanceRepository;
import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import com.amansi.paymentscommission.domain.DriverPayoutAccountRepository;
import com.amansi.paymentscommission.domain.DriverWithdrawal;
import com.amansi.paymentscommission.domain.DriverWithdrawalRepository;
import com.amansi.paymentscommission.domain.WithdrawalPolicy;
import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.UUID;

@Service
public class DriverWithdrawalService {

    private final DriverWithdrawalRepository withdrawals;
    private final DriverPayoutAccountRepository accounts;
    private final DriverBalanceRepository balances;
    private final WithdrawalPolicy policy;
    private final Clock clock;

    public DriverWithdrawalService(
            DriverWithdrawalRepository withdrawals, DriverPayoutAccountRepository accounts,
            DriverBalanceRepository balances, WithdrawalPolicy policy, Clock clock) {
        this.withdrawals = withdrawals;
        this.accounts = accounts;
        this.balances = balances;
        this.policy = policy;
        this.clock = clock;
    }

    public long minimumMinorUnits() {
        return policy.minimumMinorUnits();
    }

    @Transactional
    public DriverWithdrawal request(UUID driverId, long amountMinorUnits) {
        if (amountMinorUnits < policy.minimumMinorUnits()) {
            throw new ConflictException(
                "the amount is below the minimum withdrawal", "WITHDRAWAL_BELOW_MINIMUM",
                Map.of("minimum", policy.minimumMinorUnits()));
        }
        var account = accounts.find(driverId).orElseThrow(() -> new ConflictException(
            "add a payout account before withdrawing", "PAYOUT_ACCOUNT_REQUIRED", Map.of()));
        requireCooledDown(account);
        balances.lockDriver(driverId);
        var available = balances.balanceOf(driverId).availableMinorUnits();
        if (amountMinorUnits > available) {
            throw new ConflictException(
                "the amount is above the available balance", "INSUFFICIENT_BALANCE", Map.of("available", available));
        }
        var withdrawal = DriverWithdrawal.request(
            driverId, Money.of(amountMinorUnits, CurrencyCode.XOF), account, clock.instant());
        withdrawals.insert(withdrawal);
        return withdrawal;
    }

    private void requireCooledDown(DriverPayoutAccount account) {
        var availableAt = account.updatedAt().plus(policy.payoutAccountCooldown());
        if (availableAt.isAfter(clock.instant())) {
            throw new ConflictException(
                "the payout account was changed recently, withdrawals to it open later",
                "PAYOUT_ACCOUNT_RECENTLY_CHANGED", Map.of("availableAt", availableAt.toString()));
        }
    }

    @Transactional(readOnly = true)
    public Page<DriverWithdrawal> historyOf(UUID driverId, PageRequest pageRequest) {
        return withdrawals.findByDriver(driverId, pageRequest);
    }
}
