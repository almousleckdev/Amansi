package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.TenantId;

import java.util.List;

public interface LocationAdminRepository {
    List<Location> findByBusinessId(TenantId businessId);
}
