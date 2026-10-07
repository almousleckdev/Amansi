package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Money;

import java.time.Instant;
import java.util.UUID;

public interface DriverEarningRepository {

    boolean recordIfAbsent(UUID driverId, UUID deliveryTaskId, String orderReference, Money amount, Instant earnedAt);

    PeriodEarnings earnedBetween(UUID driverId, Instant from, Instant to);
}
