package com.amansi.driveridentity.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
import java.util.UUID;

public interface DriverProfileJpaRepository extends JpaRepository<DriverProfileJpaEntity, UUID> {
    Optional<DriverProfileJpaEntity> findByDriverAccountId(UUID driverAccountId);
}
