package com.amansi.paymentscommission.domain;

import java.util.Optional;
import java.util.UUID;

public interface DriverPayoutAccountRepository {

    Optional<DriverPayoutAccount> find(UUID driverId);

    void save(DriverPayoutAccount account);
}
