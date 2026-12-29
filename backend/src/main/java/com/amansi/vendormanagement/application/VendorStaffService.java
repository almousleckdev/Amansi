package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.PasswordReconfirmation;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.infrastructure.AuthenticatedActorContext;
import com.amansi.platform.api.AuthorizationDeniedException;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.RateLimitedException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.RateLimiter;
import com.amansi.sharedkernel.RawPassword;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.LocationScope;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffAccountRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.util.List;
import java.util.UUID;

@Service
public class VendorStaffService {

    private static final Duration PASSWORD_CHANGE_RATE_LIMIT_WINDOW = Duration.ofMinutes(10);
    private static final int MAX_PASSWORD_CHANGE_ATTEMPTS_PER_WINDOW = 5;

    private final VendorStaffAccountRepository repository;
    private final VendorStaffAccountAuthRepository authRepository;
    private final PasswordEncoder passwordEncoder;
    private final RateLimiter rateLimiter;
    private final TokenService tokenService;
    private final Clock clock;

    public VendorStaffService(
            VendorStaffAccountRepository repository, VendorStaffAccountAuthRepository authRepository,
            PasswordEncoder passwordEncoder, RateLimiter rateLimiter, TokenService tokenService, Clock clock) {
        this.repository = repository;
        this.authRepository = authRepository;
        this.passwordEncoder = passwordEncoder;
        this.rateLimiter = rateLimiter;
        this.tokenService = tokenService;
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
    public VendorStaffAccount inviteStaff(
            TenantId businessId, PhoneNumber phoneNumber, String temporaryPassword, VendorStaffRole role,
            LocationScope locationScope) {
        if (role == VendorStaffRole.OWNER) {
            throw new DomainException("owners cannot be invited; ownership is established through business registration");
        }
        requireMayManage(role);
        var password = RawPassword.of(temporaryPassword);
        if (authRepository.findByPhoneNumber(phoneNumber).isPresent()) {
            throw new DomainException("an account already exists for this phone number");
        }
        var account = VendorStaffAccount.create(businessId, phoneNumber, role, locationScope, clock.instant());
        account.assignTemporaryPassword(passwordEncoder.encode(password.value()));
        repository.save(account);
        return account;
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
        requireNotSelf(account, "you cannot deactivate your own account");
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
        StateTransitions.run(account::reactivate);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public void resetPassword(UUID staffAccountId, String temporaryPassword) {
        var account = findOrThrow(staffAccountId);
        requireNotSelf(account, "use your profile to change your own password");
        requireNotOwner(account);
        requireMayManage(account.role());
        var password = RawPassword.of(temporaryPassword);
        account.assignTemporaryPassword(passwordEncoder.encode(password.value()));
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_MANAGE)
    public void remove(UUID staffAccountId) {
        var account = findOrThrow(staffAccountId);
        requireNotSelf(account, "you cannot remove your own account");
        requireMayManage(account.role());
        StateTransitions.run(account::remove);
        repository.save(account);
    }

    @Transactional
    @TenantScoped
    public void changeOwnPassword(String currentPassword, String newPassword) {
        var account = getCurrentStaffAccount();
        var rateLimitKey = "vendor-staff-password-change-rate:%s".formatted(account.id());
        if (!rateLimiter.allowRequest(rateLimitKey, MAX_PASSWORD_CHANGE_ATTEMPTS_PER_WINDOW, PASSWORD_CHANGE_RATE_LIMIT_WINDOW)) {
            throw new RateLimitedException("too many attempts, try again later");
        }
        if (!account.hasPassword() || !passwordEncoder.matches(currentPassword, account.passwordHash())) {
            throw new DomainException("the current password is incorrect", PasswordReconfirmation.FAILURE_CODE);
        }
        var password = RawPassword.of(newPassword);
        if (passwordEncoder.matches(password.value(), account.passwordHash())) {
            throw new DomainException("the new password must be different from the current one");
        }
        account.setPasswordHash(passwordEncoder.encode(password.value()));
        repository.save(account);
        tokenService.revokeOtherSessions(AuthenticatedActorContext.current().orElseThrow());
    }

    @Transactional
    @TenantScoped
    public VendorStaffAccount getCurrentStaffAccount() {
        var accountId = AuthenticatedActorContext.current().orElseThrow().accountId();
        return findOrThrow(accountId);
    }

    private void requireNotSelf(VendorStaffAccount account, String message) {
        if (account.id().equals(requireActor().staffAccountId())) {
            throw new DomainException(message);
        }
    }

    private void requireNotOwner(VendorStaffAccount account) {
        if (account.role() == VendorStaffRole.OWNER) {
            throw new DomainException("the owner's password cannot be reset by another account");
        }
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
