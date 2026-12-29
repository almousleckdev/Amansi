package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.BusinessPhoneDirectory;
import org.jspecify.annotations.Nullable;
import org.springframework.stereotype.Component;

import java.util.Map;

@Component
class BusinessPhoneCheck {

    private final BusinessPhoneDirectory directory;

    BusinessPhoneCheck(BusinessPhoneDirectory directory) {
        this.directory = directory;
    }

    void requireUnused(@Nullable TenantId businessId, PhoneNumber phoneNumber) {
        if (directory.usedByAnother(businessId, phoneNumber)) {
            throw new ConflictException(
                "this phone number is already used by another restaurant", "BUSINESS_PHONE_TAKEN", Map.of());
        }
    }
}
