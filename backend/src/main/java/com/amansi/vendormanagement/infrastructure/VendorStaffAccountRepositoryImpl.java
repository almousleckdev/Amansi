package com.amansi.vendormanagement.infrastructure;

import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.IdDocumentType;
import com.amansi.vendormanagement.domain.OwnerIdentity;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;
import java.util.UUID;

@Repository
class VendorStaffAccountRepositoryImpl implements VendorStaffAccountRepository {

    private final VendorStaffAccountJpaRepository jpaRepository;

    VendorStaffAccountRepositoryImpl(VendorStaffAccountJpaRepository jpaRepository) {
        this.jpaRepository = jpaRepository;
    }

    @Override
    public Optional<VendorStaffAccount> findById(UUID id) {
        return jpaRepository.findById(id).filter(entity -> !entity.isRemoved()).map(this::toDomain);
    }

    @Override
    public List<VendorStaffAccount> findByBusinessId(TenantId businessId) {
        return jpaRepository.findByBusinessIdAndRemovedFalse(businessId.value()).stream().map(this::toDomain).toList();
    }

    @Override
    public boolean existsOwnerForBusiness(TenantId businessId) {
        return jpaRepository.existsByBusinessIdAndRole(businessId.value(), VendorStaffRole.OWNER.name());
    }

    @Override
    public void save(VendorStaffAccount account) {
        var businessId = account.businessId();
        if (businessId == null) {
            throw new IllegalStateException("cannot persist an unlinked vendor staff account through the tenant-scoped repository");
        }

        var existingOpt = jpaRepository.findById(account.id());
        VendorStaffAccountJpaEntity entity;
        if (existingOpt.isPresent()) {
            entity = existingOpt.get();
            entity.setRole(account.role().name());
            entity.setActive(account.isActive());
            entity.setPasswordHash(account.passwordHash());
            entity.setMustChangePassword(account.mustChangePassword());
            entity.setRemoved(account.isRemoved());
            entity.setLocationScope(LocationScopeCodec.typeOf(account.locationScope()), LocationScopeCodec.idsOf(account.locationScope()));
        } else {
            entity = new VendorStaffAccountJpaEntity(
                account.id(), businessId.value(), account.phoneNumber().value(), account.passwordHash(),
                account.role().name(), LocationScopeCodec.typeOf(account.locationScope()),
                LocationScopeCodec.idsOf(account.locationScope()), null, null, null, null,
                account.isActive(), account.mustChangePassword(), account.isRemoved(), account.createdAt());
        }
        jpaRepository.save(entity);
    }

    private VendorStaffAccount toDomain(VendorStaffAccountJpaEntity entity) {
        return VendorStaffAccount.reconstitute(
            entity.getId(),
            entity.getBusinessId() != null ? TenantId.of(entity.getBusinessId()) : null,
            PhoneNumber.of(entity.getPhoneNumber()),
            entity.getPasswordHash(),
            VendorStaffRole.valueOf(entity.getRole()),
            LocationScopeCodec.decode(entity.getLocationScopeType(), entity.getLocationScopeIds()),
            toOwnerIdentity(entity),
            entity.isActive(),
            entity.isMustChangePassword(),
            entity.isRemoved(),
            entity.getCreatedAt());
    }

    private @Nullable OwnerIdentity toOwnerIdentity(VendorStaffAccountJpaEntity entity) {
        if (entity.getOwnerFullName() == null) {
            return null;
        }
        return new OwnerIdentity(
            entity.getOwnerFullName(),
            IdDocumentType.valueOf(entity.getOwnerIdDocumentType()),
            entity.getOwnerIdFrontUrl(),
            entity.getOwnerIdBackUrl());
    }
}
