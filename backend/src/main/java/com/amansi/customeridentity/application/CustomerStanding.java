package com.amansi.customeridentity.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CustomerStanding(UUID id, @Nullable String phoneNumber, @Nullable String firstName, boolean active) {
}
