package com.amansi.driveridentity.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DriverSuspended(UUID driverId, String reason) {
}
