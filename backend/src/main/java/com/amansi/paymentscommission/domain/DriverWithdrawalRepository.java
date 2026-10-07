package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface DriverWithdrawalRepository {

    void insert(DriverWithdrawal withdrawal);

    Optional<DriverWithdrawal> findByIdForUpdate(UUID id);

    void save(DriverWithdrawal withdrawal);

    Page<DriverWithdrawal> findByStatuses(Set<WithdrawalStatus> statuses, PageRequest pageRequest);

    Page<DriverWithdrawal> findByDriver(UUID driverId, PageRequest pageRequest);
}
