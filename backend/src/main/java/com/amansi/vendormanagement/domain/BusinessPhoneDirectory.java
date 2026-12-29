package com.amansi.vendormanagement.domain;

import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import org.jspecify.annotations.Nullable;

public interface BusinessPhoneDirectory {
    boolean usedByAnother(@Nullable TenantId businessId, PhoneNumber phoneNumber);
}
