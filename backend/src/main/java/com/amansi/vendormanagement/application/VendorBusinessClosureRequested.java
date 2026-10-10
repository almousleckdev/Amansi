package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record VendorBusinessClosureRequested(UUID businessId) {
}
