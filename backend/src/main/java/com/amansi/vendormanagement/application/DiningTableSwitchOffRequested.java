package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DiningTableSwitchOffRequested(UUID locationId, UUID tableId) {
}
