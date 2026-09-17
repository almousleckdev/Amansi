package com.amansi.driveridentity.infrastructure;

import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.UUID;

interface DriverAccountJpaRepository extends JpaRepository<DriverAccountJpaEntity, UUID> {

    Optional<DriverAccountJpaEntity> findByPhoneNumber(String phoneNumber);
}
