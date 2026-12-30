package com.amansi.driveridentity.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DriverSupportRequestResolved(UUID driverId, UUID requestId) {
}
