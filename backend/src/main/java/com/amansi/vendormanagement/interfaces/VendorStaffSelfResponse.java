package com.amansi.vendormanagement.interfaces;

import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.VendorPermission;
import com.amansi.vendormanagement.domain.VendorStaffAccount;
import org.jspecify.annotations.Nullable;

import java.util.List;
import java.util.Set;
import java.util.UUID;
import java.util.stream.Stream;

public record VendorStaffSelfResponse(
    UUID staffAccountId,
    String phoneNumber,
    String role,
    UUID businessId,
    String businessDisplayName,
    String businessStatus,
    @Nullable String businessLogoUrl,
    @Nullable String businessRejectionReason,
    boolean businessCanResubmit,
    @Nullable String businessStatusReason,
    List<String> permissions,
    boolean mustChangePassword) {

    public static VendorStaffSelfResponse from(
            VendorStaffAccount account, Business business, Set<VendorPermission> granted) {
        return new VendorStaffSelfResponse(
            account.id(), account.phoneNumber().value(), account.role().name(),
            business.id().value(), business.displayName(), business.status().name(), business.logoUrl(),
            business.rejectionReason(), business.canResubmit(), business.statusReason(),
            Stream.concat(account.role().permissions().stream(), granted.stream()).distinct().map(Enum::name).sorted().toList(),
            account.mustChangePassword());
    }
}
