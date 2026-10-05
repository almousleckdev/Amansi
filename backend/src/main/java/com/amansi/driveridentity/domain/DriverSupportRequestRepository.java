package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.Page;
import com.amansi.sharedkernel.PageRequest;

import java.util.Optional;
import java.util.Set;
import java.util.UUID;

public interface DriverSupportRequestRepository {

    void insert(DriverSupportRequest request);

    Optional<DriverSupportRequest> findByIdForUpdate(UUID id);

    void save(DriverSupportRequest request);

    Page<DriverSupportRequest> findByDriver(UUID driverId, PageRequest pageRequest);

    Page<DriverSupportRequest> findByStatuses(Set<SupportRequestStatus> statuses, PageRequest pageRequest);
}
