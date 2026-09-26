package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

public record DeliveryAddress(GeoPoint pin, String landmark, @Nullable String label, @Nullable String note) {

    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MAX_NOTE_LENGTH = 200;

    public DeliveryAddress {
        if (!Double.isFinite(pin.latitude()) || !Double.isFinite(pin.longitude())) {
            throw new IllegalArgumentException("pin coordinates must be finite numbers");
        }
        landmark = landmark.trim();
        if (landmark.length() < MIN_LANDMARK_LENGTH || landmark.length() > MAX_LANDMARK_LENGTH) {
            throw new IllegalArgumentException(
                "landmark must be " + MIN_LANDMARK_LENGTH + " to " + MAX_LANDMARK_LENGTH + " characters");
        }
        label = optional(label, MAX_LABEL_LENGTH, "label");
        note = optional(note, MAX_NOTE_LENGTH, "delivery note");
    }

    private static @Nullable String optional(@Nullable String value, int maxLength, String name) {
        if (value == null) {
            return null;
        }
        var trimmed = value.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > maxLength) {
            throw new IllegalArgumentException(name + " must be at most " + maxLength + " characters");
        }
        return trimmed;
    }
}
