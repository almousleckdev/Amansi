package com.amansi.driveridentity.domain;

import com.amansi.sharedkernel.PhoneNumber;

import java.util.Collection;
import java.util.List;
import java.util.Set;
import java.util.Optional;
import java.util.UUID;

public interface DriverAccountRepository {
    Optional<DriverAccount> findById(UUID id);
    Optional<DriverAccount> findByIdForUpdate(UUID id);
    Set<UUID> findAvailableAmong(Collection<UUID> ids);
    Optional<DriverAccount> findByPhoneNumber(PhoneNumber phoneNumber);
    List<DriverAccount> findAll();
    DriverAccount save(DriverAccount account);
}
