package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.LocationScope;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class VendorStaffService {

    private final VendorStaffAccountRepository repository;
    private final Clock clock;

    public VendorStaffService(VendorStaffAccountRepository repository, Clock clock) {
        this.repository = repository;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    public VendorStaffAccount create(TenantId businessId, PhoneNumber phoneNumber, VendorStaffRole role, LocationScope locationScope) {
        if (role == VendorStaffRole.OWNER && repository.existsOwnerForBusiness(businessId)) {
            throw new DomainException("business " + businessId.value() + " already has an owner");
        }

        var account = VendorStaffAccount.create(businessId, phoneNumber, role, locationScope, clock.instant());
        repository.save(account);
        return account;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorRole({VendorStaffRole.OWNER, VendorStaffRole.MANAGER})
    public VendorStaffAccount inviteStaff(TenantId businessId, PhoneNumber phoneNumber, VendorStaffRole role, LocationScope locationScope) {
        if (role == VendorStaffRole.OWNER) {
            throw new DomainException("owners cannot be invited; ownership is established through business registration");
        }
        return create(businessId, phoneNumber, role, locationScope);
    }

    @Transactional
    @TenantScoped
    public List<VendorStaffAccount> listForBusiness(TenantId businessId) {
        return repository.findByBusinessId(businessId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorRole(VendorStaffRole.OWNER)
    public void changeRole(UUID staffAccountId, VendorStaffRole newRole) {
        var account = findOrThrow(staffAccountId);
        account.changeRole(newRole);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorRole({VendorStaffRole.OWNER, VendorStaffRole.MANAGER})
    public void changeLocationScope(UUID staffAccountId, LocationScope newScope) {
        var account = findOrThrow(staffAccountId);
        account.changeLocationScope(newScope);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    public VendorStaffAccount getCurrentStaffAccount() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return findOrThrow(accountId);
    }

    private VendorStaffAccount findOrThrow(UUID staffAccountId) {
        return repository.findById(staffAccountId)
            .orElseThrow(() -> new ResourceNotFoundException("vendor staff account not found: " + staffAccountId));
    }
}
