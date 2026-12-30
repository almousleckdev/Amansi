package com.amansi.paymentscommission.application;

import com.amansi.paymentscommission.domain.DriverBalanceRepository;
import com.amansi.paymentscommission.domain.DriverPayoutAccount;
import com.amansi.paymentscommission.domain.DriverPayoutAccountRepository;
import com.amansi.paymentscommission.domain.DriverWithdrawal;
import com.amansi.paymentscommission.domain.DriverWithdrawalRepository;
import com.amansi.paymentscommission.domain.WithdrawalPolicy;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.RequestAlreadyUsedException;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.Map;
import java.util.Optional;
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
    public DriverWithdrawal request(UUID driverId, long amountMinorUnits, @Nullable UUID requestId) {
        balances.lockDriver(driverId);
        var amount = Money.of(amountMinorUnits, CurrencyCode.XOF);
        var recorded = Optional.ofNullable(requestId).flatMap(id -> withdrawals.findByRequestId(driverId, id));
        if (recorded.isPresent()) {
            return sameRequest(recorded.get(), amount);
        }
        if (amountMinorUnits < policy.minimumMinorUnits()) {
            throw new ConflictException(
                "the amount is below the minimum withdrawal", "WITHDRAWAL_BELOW_MINIMUM",
                Map.of("minimum", policy.minimumMinorUnits()));
        }
        var account = accounts.find(driverId).orElseThrow(() -> new ConflictException(
            "add a payout account before withdrawing", "PAYOUT_ACCOUNT_REQUIRED", Map.of()));
        requireCooledDown(account);
        var available = balances.balanceOf(driverId).availableMinorUnits();
        if (amountMinorUnits > available) {
            throw new ConflictException(
                "the amount is above the available balance", "INSUFFICIENT_BALANCE", Map.of("available", available));
        }
        var withdrawal = DriverWithdrawal.request(driverId, amount, account, clock.instant());
        withdrawals.insert(withdrawal, requestId);
        return withdrawal;
    }

    private static DriverWithdrawal sameRequest(DriverWithdrawal recorded, Money amount) {
        if (!recorded.amount().equals(amount)) {
            throw new RequestAlreadyUsedException();
        }
        return recorded;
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
