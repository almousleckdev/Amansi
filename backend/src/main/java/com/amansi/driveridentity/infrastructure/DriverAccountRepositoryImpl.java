package com.amansi.driveridentity.infrastructure;

import com.amansi.driveridentity.domain.DriverAccount;
import com.amansi.driveridentity.domain.DriverAccountRepository;
import com.amansi.driveridentity.domain.DriverAccountStatus;
import com.amansi.sharedkernel.PhoneNumber;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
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
            entity.setStatus(account.status().name());
            entity.setPasswordHash(account.passwordHash());
            entity.setRejectionReason(account.rejectionReason());
        } else {
            entity = new DriverAccountJpaEntity(
                account.id(), account.phoneNumber().value(), account.status().name(),
                account.passwordHash(), account.createdAt());
        }
        var saved = jpaRepository.save(entity);
        return toDomain(saved);
    }

    private DriverAccount toDomain(DriverAccountJpaEntity entity) {
        return DriverAccount.reconstitute(
            entity.getId(),
            PhoneNumber.of(entity.getPhoneNumber()),
            DriverAccountStatus.valueOf(entity.getStatus()),
            entity.getPasswordHash(),
            entity.getRejectionReason(),
            entity.getCreatedAt());
    }
}
