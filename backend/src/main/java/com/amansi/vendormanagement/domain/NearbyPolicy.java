package com.amansi.vendormanagement.domain;

public record NearbyPolicy(int radiusMeters) {

    public NearbyPolicy {
        if (radiusMeters <= 0) {
            throw new IllegalArgumentException("the nearby radius must be positive");
        }
    }
}
