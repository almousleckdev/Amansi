package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.CashPolicyRepository;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
class CashPolicyReader {

    private final CashPolicyRepository repository;

    CashPolicyReader(CashPolicyRepository repository) {
        this.repository = repository;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public boolean staffMayCollect() {
        return repository.staffMayCollect(TenantContext.current().orElseThrow().value());
    }
}
