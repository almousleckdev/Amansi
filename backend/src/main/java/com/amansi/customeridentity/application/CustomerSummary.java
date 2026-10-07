package com.amansi.customeridentity.application;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record CustomerSummary(UUID id, @Nullable String name, @Nullable String avatarUrl) {
}
