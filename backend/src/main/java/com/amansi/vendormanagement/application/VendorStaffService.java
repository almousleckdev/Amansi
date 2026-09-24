package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.LocationScope;
import com.amansi.vendormanagement.domain.VendorPermission;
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
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public VendorStaffAccount inviteStaff(TenantId businessId, PhoneNumber phoneNumber, VendorStaffRole role, LocationScope locationScope) {
        if (role == VendorStaffRole.OWNER) {
            throw new DomainException("owners cannot be invited; ownership is established through business registration");
        }
        requireMayManage(role);
        return create(businessId, phoneNumber, role, locationScope);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_READ)
    public List<VendorStaffAccount> listForBusiness(TenantId businessId) {
        return repository.findByBusinessId(businessId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_ROLE_ASSIGN)
    public void changeRole(UUID staffAccountId, VendorStaffRole newRole) {
        if (newRole == VendorStaffRole.OWNER) {
            throw new DomainException("ownership is established through business registration, not role changes");
        }
        var account = findOrThrow(staffAccountId);
        StateTransitions.run(() -> account.changeRole(newRole));
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public void changeLocationScope(UUID staffAccountId, LocationScope newScope) {
        var account = findOrThrow(staffAccountId);
        requireMayManage(account.role());
        account.changeLocationScope(newScope);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public void deactivate(UUID staffAccountId) {
        var account = findOrThrow(staffAccountId);
        if (account.id().equals(requireActor().staffAccountId())) {
            throw new DomainException("you cannot deactivate your own account");
        }
        requireMayManage(account.role());
        StateTransitions.run(account::deactivate);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public void reactivate(UUID staffAccountId) {
        var account = findOrThrow(staffAccountId);
        requireMayManage(account.role());
        account.reactivate();
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    public VendorStaffAccount getCurrentStaffAccount() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return findOrThrow(accountId);
    }

    private void requireMayManage(VendorStaffRole targetRole) {
        var actor = requireActor();
        if (actor.role() != VendorStaffRole.OWNER && targetRole != VendorStaffRole.STAFF) {
            throw new AuthorizationDeniedException("role " + actor.role() + " may only manage staff members");
        }
    }

    private ResolvedVendorStaffActor requireActor() {
        return VendorStaffActorContext.current()
            .orElseThrow(() -> new AuthorizationDeniedException("no authenticated vendor staff context"));
    }

    private VendorStaffAccount findOrThrow(UUID staffAccountId) {
        return repository.findById(staffAccountId)
            .orElseThrow(() -> new ResourceNotFoundException("vendor staff account not found: " + staffAccountId));
    }
}
