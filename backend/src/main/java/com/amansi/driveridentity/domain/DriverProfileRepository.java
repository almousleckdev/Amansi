package com.amansi.driveridentity.domain;

import java.util.Optional;
import java.util.UUID;

public interface DriverProfileRepository {
    Optional<DriverProfile> findByAccountId(UUID driverAccountId);
    void save(DriverProfile profile);
}
