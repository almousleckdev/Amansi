package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverProfile;
import com.amansi.driveridentity.domain.DriverProfileRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;
import java.util.UUID;

@Repository
class DriverProfileRepositoryImpl implements DriverProfileRepository {
    private final DriverProfileJpaRepository jpaRepository;

    public DriverProfileRepositoryImpl(DriverProfileJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<DriverProfile> findByAccountId(UUID driverAccountId) {
        return jpaRepository.findByDriverAccountId(driverAccountId)
            .map(DriverProfileEntityMapper::toDomain);
    }

    @Override
    public void save(DriverProfile profile) {
        DriverProfileJpaEntity entity = jpaRepository.findById(profile.id()).orElseGet(DriverProfileJpaEntity::new);
        DriverProfileEntityMapper.applyTo(entity, profile);
        jpaRepository.save(entity);
    }
}
