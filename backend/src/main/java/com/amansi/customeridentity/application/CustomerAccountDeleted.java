package com.amansi.customeridentity.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.util.UUID;

@NamedInterface
public record CustomerAccountDeleted(UUID customerId, @Nullable String avatarUrl) {
}
