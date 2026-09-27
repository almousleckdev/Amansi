package com.amansi.cartordering.domain;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

public record DeliveryAddress(
    GeoPoint pin,
    String landmark,
    @Nullable String label,
    @Nullable String note,
    @Nullable String recipientName,
    @Nullable String recipientPhone,
    @Nullable String street,
    @Nullable String neighborhood,
    @Nullable String city,
    @Nullable String buildingDetails) {

    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MAX_NOTE_LENGTH = 200;
    public static final int MAX_RECIPIENT_NAME_LENGTH = 100;
    public static final int MAX_STREET_LENGTH = 200;
    public static final int MAX_NEIGHBORHOOD_LENGTH = 100;
    public static final int MAX_CITY_LENGTH = 100;
    public static final int MAX_BUILDING_DETAILS_LENGTH = 200;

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
        recipientName = optional(recipientName, MAX_RECIPIENT_NAME_LENGTH, "recipient name");
        recipientPhone = recipientPhone == null ? null : PhoneNumber.of(recipientPhone).value();
        street = optional(street, MAX_STREET_LENGTH, "street");
        neighborhood = optional(neighborhood, MAX_NEIGHBORHOOD_LENGTH, "neighborhood");
        city = optional(city, MAX_CITY_LENGTH, "city");
        buildingDetails = optional(buildingDetails, MAX_BUILDING_DETAILS_LENGTH, "building details");
    }

    public DeliveryAddress(GeoPoint pin, String landmark, @Nullable String label, @Nullable String note) {
        this(pin, landmark, label, note, null, null, null, null, null, null);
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
