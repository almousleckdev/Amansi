package com.amansi.vendormanagement.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record BusinessIdentityView(String displayName, @Nullable String logoUrl) {
}
