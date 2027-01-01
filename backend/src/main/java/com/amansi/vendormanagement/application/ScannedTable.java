package com.amansi.vendormanagement.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record ScannedTable(UUID tableId, UUID locationId, int number, int seats, boolean takesOrders) {
}
