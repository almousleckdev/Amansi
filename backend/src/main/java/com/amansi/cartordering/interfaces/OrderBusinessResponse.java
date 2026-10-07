package com.amansi.cartordering.interfaces;

import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record OrderBusinessResponse(UUID id, String displayName, @Nullable String logoUrl) {
}
