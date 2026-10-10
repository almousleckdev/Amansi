package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record VendorApplicationRejected(UUID businessId, String displayName, String email, String reason, boolean canResubmit) {
}
