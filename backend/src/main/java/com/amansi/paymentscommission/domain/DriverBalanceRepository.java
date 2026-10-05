package com.amansi.paymentscommission.domain;

import java.util.UUID;

public interface DriverBalanceRepository {

    void lockDriver(UUID driverId);

    DriverBalance balanceOf(UUID driverId);
}
