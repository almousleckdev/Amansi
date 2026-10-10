package com.amansi.paymentscommission.application;

import com.amansi.deliverydispatch.application.DeliveryCompleted;
import com.amansi.paymentscommission.domain.DriverBalanceRepository;
import com.amansi.paymentscommission.domain.DriverEarningRepository;
import com.amansi.paymentscommission.domain.DriverTransaction;
import com.amansi.paymentscommission.domain.DriverTransactionRepository;
import com.amansi.paymentscommission.domain.EarningsPeriod;
import com.amansi.paymentscommission.domain.TipRepository;
import com.amansi.sharedkernel.CurrencyCode;
import com.amansi.sharedkernel.Money;
import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.temporal.ChronoUnit;
import java.util.UUID;

@Service
public class DriverEarningsService {

    private static final CurrencyCode CURRENCY = CurrencyCode.XOF;

    private final DriverEarningRepository earnings;
    private final DriverBalanceRepository balances;
    private final DriverTransactionRepository transactions;
    private final TipRepository tips;
    private final Clock clock;

    public DriverEarningsService(
            DriverEarningRepository earnings, DriverBalanceRepository balances,
            DriverTransactionRepository transactions, TipRepository tips, Clock clock) {
        this.earnings = earnings;
        this.balances = balances;
        this.transactions = transactions;
        this.tips = tips;
        this.clock = clock;
    }

    @Transactional
    public void record(DeliveryCompleted completed) {
        earnings.recordIfAbsent(
            completed.driverId(), completed.deliveryTaskId(), completed.orderReference(), completed.earning(),
            completed.completedAt());
    }

    @Transactional(readOnly = true)
    public DriverEarningsSummary summary(UUID driverId, EarningsPeriod period) {
        var now = clock.instant();
        var inPeriod = earnings.earnedBetween(driverId, period.startAt(now), now.plus(1, ChronoUnit.DAYS));
        var inPeriodTips = tips.tipsOfDriverBetween(driverId, period.startAt(now), now.plus(1, ChronoUnit.DAYS));
        var balance = balances.balanceOf(driverId);
        return new DriverEarningsSummary(
            inPeriod.deliveries(), Money.of(inPeriod.earningMinorUnits(), CURRENCY), Money.of(inPeriodTips, CURRENCY),
            Money.of(Math.max(0, balance.availableMinorUnits()), CURRENCY),
            Money.of(balance.pendingMinorUnits(), CURRENCY), Money.of(balance.paidOutMinorUnits(), CURRENCY));
    }

    @Transactional(readOnly = true)
    public Page<DriverTransaction> transactions(UUID driverId, PageRequest pageRequest) {
        return transactions.pageOf(driverId, pageRequest);
    }
}
