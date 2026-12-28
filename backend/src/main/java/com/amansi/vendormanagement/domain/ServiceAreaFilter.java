package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

public record ServiceAreaFilter(@Nullable LocationStatus status, @Nullable String search) {
}
