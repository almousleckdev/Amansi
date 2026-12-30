package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;
import org.jspecify.annotations.Nullable;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface DriverWithdrawalRepository {

    void insert(DriverWithdrawal withdrawal, @Nullable UUID requestId);

    Optional<DriverWithdrawal> findByRequestId(UUID driverId, UUID requestId);

    Optional<DriverWithdrawal> findByIdForUpdate(UUID id);

    void save(DriverWithdrawal withdrawal);

    Page<DriverWithdrawal> findByStatuses(Set<WithdrawalStatus> statuses, PageRequest pageRequest);

    Page<DriverWithdrawal> findByDriver(UUID driverId, PageRequest pageRequest);
}
