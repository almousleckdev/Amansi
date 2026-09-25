package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerAccountStatus;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.api.StateTransitions;
import com.amansi.platformadmin.application.AuditLogService;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
public class CustomerAdminService {

    public static final int MAX_PAGE_SIZE = 100;

    private static final String RESOURCE_TYPE = "CustomerAccount";

    private final CustomerAccountRepository accountRepository;
    private final AuditLogService auditLogService;
    private final Clock clock;

    public CustomerAdminService(
            CustomerAccountRepository accountRepository, AuditLogService auditLogService, Clock clock) {
        this.accountRepository = accountRepository;
        this.auditLogService = auditLogService;
        this.clock = clock;
    }

    @RequiresPermission(Permission.CUSTOMER_READ)
    @Transactional(readOnly = true)
    public CustomerListPage list(
            @Nullable String phoneSearch, @Nullable CustomerSignInMethod signInMethod,
            @Nullable CustomerAccountStatus status, int page, int size) {
        if (page < 0 || size < 1 || size > MAX_PAGE_SIZE) {
            throw new DomainException("page must be 0 or more and size between 1 and " + MAX_PAGE_SIZE);
        }
        var result = accountRepository.search(digitsOnly(phoneSearch), signInMethod, status, page, size);
        return new CustomerListPage(result.items().stream().map(CustomerAdminService::summaryOf).toList(), result.total(), page, size);
    }

    @RequiresPermission(Permission.CUSTOMER_READ)
    @Transactional(readOnly = true)
    public CustomerSummary detail(UUID customerId) {
        return summaryOf(findOrThrow(customerId));
    }

    @RequiresPermission(Permission.CUSTOMER_BLOCK)
    @Transactional
    public void block(UUID customerId, String reason) {
        var account = findOrThrow(customerId);
        StateTransitions.run(() -> account.block(reason, clock.instant()));
        accountRepository.save(account);
        auditLogService.recordAdminAction("CUSTOMER_BLOCKED", RESOURCE_TYPE, customerId.toString(), account.statusReason());
    }

    @RequiresPermission(Permission.CUSTOMER_UNBLOCK)
    @Transactional
    public void unblock(UUID customerId) {
        var account = findOrThrow(customerId);
        StateTransitions.run(() -> account.unblock(clock.instant()));
        accountRepository.save(account);
        auditLogService.recordAdminAction("CUSTOMER_UNBLOCKED", RESOURCE_TYPE, customerId.toString(), null);
    }

    @RequiresPermission(Permission.CUSTOMER_DELETE)
    @Transactional
    public void delete(UUID customerId, String reason) {
        var account = findOrThrow(customerId);
        StateTransitions.run(() -> account.delete(reason, clock.instant()));
        accountRepository.save(account);
        auditLogService.recordAdminAction("CUSTOMER_DELETED", RESOURCE_TYPE, customerId.toString(), account.statusReason());
    }

    private CustomerAccount findOrThrow(UUID customerId) {
        return accountRepository.findById(customerId)
            .orElseThrow(() -> new ResourceNotFoundException("customer not found: " + customerId));
    }

    private static String digitsOnly(@Nullable String search) {
        return search == null ? "" : search.replaceAll("[^0-9+]", "");
    }

    private static CustomerSummary summaryOf(CustomerAccount account) {
        return new CustomerSummary(
            account.id(), account.phoneNumber() == null ? null : account.phoneNumber().value(),
            account.phoneVerified(), account.signInMethods(), account.hasPassword(), account.status(),
            account.statusReason(), account.statusChangedAt(), account.createdAt());
    }

    public record CustomerSummary(
        UUID id, @Nullable String phoneNumber, boolean phoneVerified, List<CustomerSignInMethod> signInMethods,
        boolean hasPassword, CustomerAccountStatus status, @Nullable String statusReason,
        @Nullable Instant statusChangedAt, Instant registeredAt) {
    }

    public record CustomerListPage(List<CustomerSummary> items, long total, int page, int size) {
    }
}
