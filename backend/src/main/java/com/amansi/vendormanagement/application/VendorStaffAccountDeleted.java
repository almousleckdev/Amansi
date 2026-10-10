package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record VendorStaffAccountDeleted(UUID staffAccountId, List<String> storedFileUrls) {
}
