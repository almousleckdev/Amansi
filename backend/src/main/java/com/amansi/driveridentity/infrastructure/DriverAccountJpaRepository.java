package com.amansi.driveridentity.infrastructure;

import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

interface DriverAccountJpaRepository extends JpaRepository<DriverAccountJpaEntity, UUID> {
    Optional<DriverAccountJpaEntity> findByPhoneNumber(String phoneNumber);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from DriverAccountJpaEntity a where a.id = :id")
    Optional<DriverAccountJpaEntity> findByIdForUpdate(@Param("id") UUID id);

    @Query("select a.id from DriverAccountJpaEntity a "
        + "where a.id in :ids and a.status = 'APPROVED' and a.availability = 'ONLINE_AVAILABLE'")
    List<UUID> findAvailableAmong(@Param("ids") Collection<UUID> ids);
}
