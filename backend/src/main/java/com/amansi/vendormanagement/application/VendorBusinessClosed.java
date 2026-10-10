package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.List;
import java.util.UUID;

@NamedInterface
public record VendorBusinessClosed(UUID businessId, List<UUID> staffAccountIds, List<String> storedFileUrls) {
}
