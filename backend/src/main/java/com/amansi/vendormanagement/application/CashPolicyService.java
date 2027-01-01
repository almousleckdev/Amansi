package com.amansi.vendormanagement.application;

import com.amansi.platform.tenancy.TenantContext;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.CashPolicyRepository;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import com.amansi.vendormanagement.domain.VendorStaffRole;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Set;

@Service
public class CashPolicyService {

    private final CashPolicyRepository repository;
    private final CashPolicyReader reader;

    public CashPolicyService(CashPolicyRepository repository, CashPolicyReader reader) {
        this.repository = repository;
        this.reader = reader;
    }

    public Set<VendorPermission> grantedTo(VendorStaffAccount account) {
        var allowed = account.role() == VendorStaffRole.STAFF && account.isLinkedToBusiness() && reader.staffMayCollect();
        return allowed ? Set.of(VendorPermission.CASH_COLLECT) : Set.of();
    }

    @RequiresVendorPermission(VendorPermission.STAFF_READ)
    public boolean staffMayCollect() {
        return reader.staffMayCollect();
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.STAFF_ROLE_ASSIGN)
    public boolean allowStaff(boolean allowed) {
        repository.setStaffMayCollect(TenantContext.current().orElseThrow().value(), allowed);
        return allowed;
    }
}
