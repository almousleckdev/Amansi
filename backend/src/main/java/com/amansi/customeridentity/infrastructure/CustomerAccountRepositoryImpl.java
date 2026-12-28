package com.amansi.customeridentity.infrastructure;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.customeridentity.domain.CustomerPage;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Repository;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class CustomerAccountRepositoryImpl implements CustomerAccountRepository {

    private final CustomerAccountJpaRepository jpaRepository;

    CustomerAccountRepositoryImpl(CustomerAccountJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<CustomerAccount> findById(UUID id) {
        return jpaRepository.findById(id).map(this::toDomain);
    }

    @Override
    public List<CustomerAccount> findAllById(Collection<UUID> ids) {
        return jpaRepository.findAllById(ids).stream().map(this::toDomain).toList();
    }

    @Override
    public Optional<CustomerAccount> findByPhoneNumber(PhoneNumber phoneNumber) {
        return jpaRepository.findByPhoneNumber(phoneNumber.value()).map(this::toDomain);
    }

    @Override
    public Optional<CustomerAccount> findByGoogleSubject(String googleSubject) {
        return jpaRepository.findByGoogleSubject(googleSubject).map(this::toDomain);
    }

    @Override
    public Optional<CustomerAccount> findByAppleSubject(String appleSubject) {
        return jpaRepository.findByAppleSubject(appleSubject).map(this::toDomain);
    }

    @Override
    public CustomerPage search(
            String phoneFragment, @Nullable CustomerSignInMethod signInMethod, @Nullable CustomerAccountStatus status,
            int page, int size) {
        var method = signInMethod == null ? "ALL" : signInMethod.name();
        var statusFilter = status == null ? "NOT_DELETED" : status.name();
        var result = jpaRepository.search(phoneFragment, method, statusFilter, PageRequest.of(page, size));
        return new CustomerPage(result.getContent().stream().map(this::toDomain).toList(), result.getTotalElements());
    }

    @Override
    public CustomerAccount save(CustomerAccount account) {
        var entity = new CustomerAccountJpaEntity(
            account.id(),
            account.phoneNumber() != null ? account.phoneNumber().value() : null,
            account.phoneVerified(),
            account.googleSubject(),
            account.appleSubject(),
            account.passwordHash(),
            account.status().name(),
            account.statusReason(),
            account.statusChangedAt(),
            account.createdAt(),
            account.name(),
            account.email() != null ? account.email().value() : null,
            account.avatarUrl());
        var saved = jpaRepository.save(entity);
        return toDomain(saved);
    }

    @Override
    public void remove(CustomerAccount account) {
        jpaRepository.deleteById(account.id());
        jpaRepository.flush();
    }

    private CustomerAccount toDomain(CustomerAccountJpaEntity entity) {
        return CustomerAccount.reconstitute(
            entity.getId(),
            entity.getPhoneNumber() != null ? PhoneNumber.of(entity.getPhoneNumber()) : null,
            entity.isPhoneVerified(),
            entity.getGoogleSubject(),
            entity.getAppleSubject(),
            entity.getPasswordHash(),
            CustomerAccountStatus.valueOf(entity.getStatus()),
            entity.getStatusReason(),
            entity.getStatusChangedAt(),
            entity.getCreatedAt(),
            entity.getName(),
            entity.getEmail() != null ? Email.of(entity.getEmail()) : null,
            entity.getAvatarUrl());
    }
}
