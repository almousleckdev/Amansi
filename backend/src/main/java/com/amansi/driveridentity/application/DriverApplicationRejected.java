package com.amansi.driveridentity.application;

import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record DriverApplicationRejected(UUID driverId, String reason) {
}
