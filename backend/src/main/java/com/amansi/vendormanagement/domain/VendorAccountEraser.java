package com.amansi.vendormanagement.domain;

import java.util.UUID;

public interface VendorAccountEraser {
    ErasedVendorAccounts eraseStaffAccount(UUID staffAccountId);

    ErasedVendorAccounts closeBusiness(UUID businessId);
}
