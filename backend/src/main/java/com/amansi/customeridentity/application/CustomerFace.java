package com.amansi.customeridentity.application;

import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public record CustomerFace(@Nullable String firstName, @Nullable String avatarUrl) {
}
