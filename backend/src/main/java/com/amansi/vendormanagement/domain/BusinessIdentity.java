package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record BusinessIdentity(UUID businessId, String displayName, @Nullable String logoUrl) {
}
