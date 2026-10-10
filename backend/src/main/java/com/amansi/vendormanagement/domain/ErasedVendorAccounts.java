package com.amansi.vendormanagement.domain;

import java.util.List;
import java.util.UUID;

public record ErasedVendorAccounts(List<UUID> staffAccountIds, List<String> storedFileUrls) {
}
