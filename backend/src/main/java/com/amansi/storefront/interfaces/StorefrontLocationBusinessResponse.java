package com.amansi.storefront.interfaces;

import java.util.UUID;
import org.jspecify.annotations.Nullable;

public record StorefrontLocationBusinessResponse(
    UUID id, String displayName, @Nullable String logoUrl, @Nullable String coverImageUrl, String type) {
}
