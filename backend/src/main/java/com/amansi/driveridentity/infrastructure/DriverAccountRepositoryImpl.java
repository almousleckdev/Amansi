package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.driveridentity.domain.DriverAvailability;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.HashSet;
import java.util.List;
import java.util.Optional;
import java.util.Set;
import java.util.UUID;

@Repository
class DriverAccountRepositoryImpl implements DriverAccountRepository {

    private final DriverAccountJpaRepository jpaRepository;

    DriverAccountRepositoryImpl(DriverAccountJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<DriverAccount> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public Optional<DriverAccount> findByIdForUpdate(UUID id) {
        return jpaRepository.findByIdForUpdate(id).map(this::toDomain);
    }

    @Override
    public Set<UUID> findAvailableAmong(Collection<UUID> ids) {
        return ids.isEmpty() ? Set.of() : new HashSet<>(jpaRepository.findAvailableAmong(ids));
    }

    @Override
    public Optional<DriverAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
        return jpaRepository.findByPhoneNumber(phoneNumber.value()).map(this::toDomain);
    }

    @Override
    public List<DriverAccount> findAll() {
        return jpaRepository.findAll().stream().map(this::toDomain).toList();
    }

    @Override
    public DriverAccount save(DriverAccount account) {
        var existingOpt = jpaRepository.findById(account.id());
        DriverAccountJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setPhoneNumber(account.phoneNumber().value());
            entity.setStatus(account.status().name());
            entity.setAvailability(account.availability().name());
            entity.setPasswordHash(account.passwordHash());
            entity.setStatusReason(account.statusReason());
            entity.setResubmissionAllowed(account.resubmissionAllowed());
            entity.setResubmissionCount(account.resubmissionCount());
        } else {
            entity = new DriverAccountJpaEntity(
                account.id(), account.phoneNumber().value(), account.status().name(),
                account.availability().name(), account.passwordHash(), account.createdAt());
        }
        var saved = jpaRepository.save(entity);
        return toDomain(saved);
    }

    private DriverAccount toDomain(DriverAccountJpaEntity entity) {
        return DriverAccount.reconstitute(
            entity.getId(),
            PhoneNumber.of(entity.getPhoneNumber()),
            DriverAccountStatus.valueOf(entity.getStatus()),
            DriverAvailability.valueOf(entity.getAvailability()),
            entity.getPasswordHash(),
            entity.getStatusReason(),
            entity.isResubmissionAllowed(),
            entity.getResubmissionCount(),
            entity.getCreatedAt());
    }
}
