package com.amansi.paymentscommission.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.UUID;

public interface DriverTransactionRepository {

    Page<DriverTransaction> pageOf(UUID driverId, PageRequest pageRequest);
}
