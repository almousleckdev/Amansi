package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

public record ServiceAreaFilter(@Nullable LocationStatus status, @Nullable String search, @Nullable Integer minRadiusMeters) {

    public ServiceAreaFilter {
        if (minRadiusMeters != null && minRadiusMeters < 0) {
            throw new IllegalArgumentException("the minimum radius must not be negative");
        }
    }
}
