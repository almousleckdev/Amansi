package com.amansi.storefront.interfaces;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

final class PinParameters {

    private PinParameters() {
    }

    static @Nullable GeoPoint toGeoPoint(@Nullable Double lat, @Nullable Double lng) {
        if (lat == null && lng == null) {
            return null;
        }
        if (lat == null || lng == null) {
            throw new IllegalArgumentException("lat and lng must be provided together");
        }
        if (!Double.isFinite(lat) || !Double.isFinite(lng)) {
            throw new IllegalArgumentException("lat and lng must be finite numbers");
        }
        return GeoPoint.of(lat, lng);
    }
}
