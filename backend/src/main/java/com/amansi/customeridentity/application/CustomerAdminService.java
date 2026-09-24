package com.amansi.customeridentity.application;

import com.amansi.customeridentity.domain.CustomerAccount;
import com.amansi.customeridentity.domain.CustomerAccountRepository;
import com.amansi.customeridentity.domain.CustomerSignInMethod;
import com.amansi.platform.api.DomainException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platformadmin.application.RequiresPermission;
import com.amansi.platformadmin.domain.Permission;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.List;
import java.util.UUID;

@Service
public class CustomerAdminService {

    public static final int MAX_PAGE_SIZE = 100;

    private final CustomerAccountRepository accountRepository;

    public CustomerAdminService(CustomerAccountRepository accountRepository) {
        this.accountRepository = accountRepository;
    }

    @RequiresPermission(Permission.CUSTOMER_READ)
    @Transactional(readOnly = true)
    public CustomerListPage list(@Nullable String phoneSearch, @Nullable CustomerSignInMethod signInMethod, int page, int size) {
        if (page < 0 || size < 1 || size > MAX_PAGE_SIZE) {
            throw new DomainException("page must be 0 or more and size between 1 and " + MAX_PAGE_SIZE);
        }
        var result = accountRepository.search(digitsOnly(phoneSearch), signInMethod, page, size);
        return new CustomerListPage(result.items().stream().map(CustomerAdminService::summaryOf).toList(), result.total(), page, size);
    }

    @RequiresPermission(Permission.CUSTOMER_READ)
    @Transactional(readOnly = true)
    public CustomerSummary detail(UUID customerId) {
        return accountRepository.findById(customerId)
            .map(CustomerAdminService::summaryOf)
            .orElseThrow(() -> new ResourceNotFoundException("customer not found: " + customerId));
    }

    private static String digitsOnly(@Nullable String search) {
        return search == null ? "" : search.replaceAll("[^0-9+]", "");
    }

    private static CustomerSummary summaryOf(CustomerAccount account) {
        return new CustomerSummary(
            account.id(), account.phoneNumber() == null ? null : account.phoneNumber().value(),
            account.phoneVerified(), account.signInMethods(), account.hasPassword(), account.createdAt());
    }

    public record CustomerSummary(
        UUID id, @Nullable String phoneNumber, boolean phoneVerified, List<CustomerSignInMethod> signInMethods,
        boolean hasPassword, Instant registeredAt) {
    }

    public record CustomerListPage(List<CustomerSummary> items, long total, int page, int size) {
    }
}
