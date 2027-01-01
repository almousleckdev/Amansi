package com.amansi.vendormanagement.domain;

import java.util.UUID;

public interface CashPolicyRepository {

    boolean staffMayCollect(UUID businessId);

    void setStaffMayCollect(UUID businessId, boolean allowed);
}
