package com.amansi.vendormanagement.application;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.sharedkernel.Email;
import com.amansi.sharedkernel.PhoneNumber;
import com.amansi.vendormanagement.domain.IdDocumentType;
import org.jspecify.annotations.Nullable;
import org.springframework.web.multipart.MultipartFile;

import java.util.List;
import java.util.UUID;

public record VendorResubmission(
    String legalName,
    String displayName,
    PhoneNumber businessPhoneNumber,
    Email businessEmail,
    BusinessType businessType,
    UUID primaryCategoryId,
    List<UUID> additionalCategoryIds,
    String ownerFullName,
    IdDocumentType ownerIdDocumentType,
    @Nullable MultipartFile certificate,
    @Nullable MultipartFile logo,
    @Nullable MultipartFile ownerIdFront,
    @Nullable MultipartFile ownerIdBack) {
}
