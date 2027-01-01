package com.amansi.storefront.interfaces;

import jakarta.validation.constraints.NotNull;
import org.jspecify.annotations.Nullable;

public record NewsPreference(@NotNull @Nullable Boolean enabled) {
}
