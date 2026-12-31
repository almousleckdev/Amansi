package com.amansi.vendormanagement.application;

import com.amansi.identityinfrastructure.application.PasswordReconfirmation;
import com.amansi.identityinfrastructure.application.TokenService;
import com.amansi.identityinfrastructure.domain.ActorType;
import com.amansi.platform.api.AccountNotFoundException;
import com.amansi.vendormanagement.domain.ErasedVendorAccounts;
import com.amansi.vendormanagement.domain.VendorAccountEraser;
import com.amansi.vendormanagement.domain.VendorStaffAccountAuthRepository;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@Service
public class VendorAccountDeletionService {

    private final VendorStaffAccountAuthRepository accounts;
    private final UnregisteredVendorAccounts unregisteredAccounts;
    private final VendorAccountEraser eraser;
    private final TokenService tokenService;
    private final PasswordReconfirmation passwordReconfirmation;
    private final ApplicationEventPublisher events;

    public VendorAccountDeletionService(
            VendorStaffAccountAuthRepository accounts, UnregisteredVendorAccounts unregisteredAccounts,
            VendorAccountEraser eraser, TokenService tokenService, PasswordReconfirmation passwordReconfirmation,
            ApplicationEventPublisher events) {
        this.accounts = accounts;
        this.unregisteredAccounts = unregisteredAccounts;
        this.eraser = eraser;
        this.tokenService = tokenService;
        this.passwordReconfirmation = passwordReconfirmation;
        this.events = events;
    }

    @Transactional
    public void deleteOwnAccount(UUID staffAccountId, @Nullable String password) {
        var account = accounts.findById(staffAccountId)
            .filter(found -> !found.isRemoved())
            .orElseThrow(() -> new AccountNotFoundException(staffAccountId.toString()));
        passwordReconfirmation.require(staffAccountId, account.passwordHash(), password);
        if (account.role() == VendorStaffRole.OWNER && account.isLinkedToBusiness()) {
            closeBusiness(account.businessId().value());
        } else {
            endStaffAccount(staffAccountId, eraser.eraseStaffAccount(staffAccountId));
        }
    }

    @Transactional
    public void deleteUnregisteredAccount(UUID accountId, @Nullable String password) {
        var erased = unregisteredAccounts.whileLocked(accountId, account -> {
            passwordReconfirmation.require(accountId, account.passwordHash(), password);
            return eraser.eraseStaffAccount(accountId);
        });
        endStaffAccount(accountId, erased);
    }

    private void closeBusiness(UUID businessId) {
        events.publishEvent(new VendorBusinessClosureRequested(businessId));
        var erased = eraser.closeBusiness(businessId);
        erased.staffAccountIds().forEach(id -> tokenService.revokeSessions(id, ActorType.VENDOR_STAFF));
        events.publishEvent(new VendorBusinessClosed(businessId, erased.staffAccountIds(), erased.storedFileUrls()));
    }

    private void endStaffAccount(UUID staffAccountId, ErasedVendorAccounts erased) {
        tokenService.revokeSessions(staffAccountId, ActorType.VENDOR_STAFF);
        events.publishEvent(new VendorStaffAccountDeleted(staffAccountId, erased.storedFileUrls()));
    }
}
