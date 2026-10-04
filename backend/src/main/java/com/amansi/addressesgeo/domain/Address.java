package com.amansi.addressesgeo.domain;

import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.PhoneNumber;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Address {

    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_DELIVERY_NOTE_LENGTH = 200;
    public static final int MAX_RECIPIENT_NAME_LENGTH = 100;
    public static final int MAX_STREET_LENGTH = 200;
    public static final int MAX_NEIGHBORHOOD_LENGTH = 100;
    public static final int MAX_CITY_LENGTH = 100;
    public static final int MAX_BUILDING_DETAILS_LENGTH = 200;

    private final UUID id;
    private final UUID customerId;
    private String label;
    private GeoPoint pin;
    private String landmark;
    private @Nullable String deliveryNote;
    private @Nullable String recipientName;
    private @Nullable String recipientPhone;
    private @Nullable Gender recipientGender;
    private @Nullable String street;
    private @Nullable String neighborhood;
    private @Nullable String city;
    private @Nullable String buildingDetails;
    private boolean isDefault;
    private final Instant createdAt;
    private Instant updatedAt;

    private Address(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            @Nullable String recipientName, @Nullable String recipientPhone, @Nullable Gender recipientGender,
            @Nullable String street, @Nullable String neighborhood, @Nullable String city,
            @Nullable String buildingDetails, boolean isDefault, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.label = label;
        this.pin = pin;
        this.landmark = landmark;
        this.deliveryNote = deliveryNote;
        this.recipientName = recipientName;
        this.recipientPhone = recipientPhone;
        this.recipientGender = recipientGender;
        this.street = street;
        this.neighborhood = neighborhood;
        this.city = city;
        this.buildingDetails = buildingDetails;
        this.isDefault = isDefault;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Address create(
            UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            String recipientName, String recipientPhone, @Nullable Gender recipientGender, @Nullable String street,
            @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails, boolean isDefault,
            Instant now) {
        return new Address(
            UUID.randomUUID(), customerId, requireLabel(label), requireFinite(pin), requireLandmark(landmark),
            normalizeNote(deliveryNote), requireRecipientName(recipientName), requireRecipientPhone(recipientPhone),
            recipientGender, optionalStreet(street), optionalNeighborhood(neighborhood), optionalCity(city),
            optionalBuildingDetails(buildingDetails), isDefault, now, now);
    }

    public static Address reconstitute(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            @Nullable String recipientName, @Nullable String recipientPhone, @Nullable Gender recipientGender,
            @Nullable String street, @Nullable String neighborhood, @Nullable String city,
            @Nullable String buildingDetails, boolean isDefault, Instant createdAt, Instant updatedAt) {
        return new Address(
            id, customerId, label, pin, landmark, deliveryNote, recipientName, recipientPhone, recipientGender, street,
            neighborhood, city, buildingDetails, isDefault, createdAt, updatedAt);
    }

    public void edit(
            String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, String recipientName,
            String recipientPhone, @Nullable Gender recipientGender, @Nullable String street,
            @Nullable String neighborhood, @Nullable String city, @Nullable String buildingDetails, Instant now) {
        var checkedLabel = requireLabel(label);
        var checkedPin = requireFinite(pin);
        var checkedLandmark = requireLandmark(landmark);
        var checkedNote = normalizeNote(deliveryNote);
        var checkedRecipientName = requireRecipientName(recipientName);
        var checkedRecipientPhone = requireRecipientPhone(recipientPhone);
        var checkedStreet = optionalStreet(street);
        var checkedNeighborhood = optionalNeighborhood(neighborhood);
        var checkedCity = optionalCity(city);
        var checkedBuildingDetails = optionalBuildingDetails(buildingDetails);
        this.label = checkedLabel;
        this.pin = checkedPin;
        this.landmark = checkedLandmark;
        this.deliveryNote = checkedNote;
        this.recipientName = checkedRecipientName;
        this.recipientPhone = checkedRecipientPhone;
        this.recipientGender = recipientGender;
        this.street = checkedStreet;
        this.neighborhood = checkedNeighborhood;
        this.city = checkedCity;
        this.buildingDetails = checkedBuildingDetails;
        this.updatedAt = now;
    }

    public void markDefault(Instant now) {
        this.isDefault = true;
        this.updatedAt = now;
    }

    public void clearDefault() {
        this.isDefault = false;
    }

    public UUID id() {
        return id;
    }

    public UUID customerId() {
        return customerId;
    }

    public String label() {
        return label;
    }

    public GeoPoint pin() {
        return pin;
    }

    public String landmark() {
        return landmark;
    }

    public @Nullable String deliveryNote() {
        return deliveryNote;
    }

    public @Nullable String recipientName() {
        return recipientName;
    }

    public @Nullable String recipientPhone() {
        return recipientPhone;
    }

    public @Nullable Gender recipientGender() {
        return recipientGender;
    }

    public @Nullable String street() {
        return street;
    }

    public @Nullable String neighborhood() {
        return neighborhood;
    }

    public @Nullable String city() {
        return city;
    }

    public @Nullable String buildingDetails() {
        return buildingDetails;
    }

    public boolean isDefault() {
        return isDefault;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public Instant updatedAt() {
        return updatedAt;
    }

    private static String requireLabel(String label) {
        var trimmed = label.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_LABEL_LENGTH) {
            throw new IllegalArgumentException("label must be 1 to " + MAX_LABEL_LENGTH + " characters");
        }
        return trimmed;
    }

    private static GeoPoint requireFinite(GeoPoint pin) {
        if (!Double.isFinite(pin.latitude()) || !Double.isFinite(pin.longitude())) {
            throw new IllegalArgumentException("pin coordinates must be finite numbers");
        }
        return pin;
    }

    private static String requireLandmark(String landmark) {
        var trimmed = landmark.trim();
        if (trimmed.length() < MIN_LANDMARK_LENGTH || trimmed.length() > MAX_LANDMARK_LENGTH) {
            throw new IllegalArgumentException(
                "landmark must be " + MIN_LANDMARK_LENGTH + " to " + MAX_LANDMARK_LENGTH + " characters");
        }
        return trimmed;
    }

    private static String requireRecipientName(String recipientName) {
        var trimmed = recipientName.trim();
        if (trimmed.isEmpty() || trimmed.length() > MAX_RECIPIENT_NAME_LENGTH) {
            throw new IllegalArgumentException(
                "recipient name must be 1 to " + MAX_RECIPIENT_NAME_LENGTH + " characters");
        }
        return trimmed;
    }

    private static String requireRecipientPhone(String recipientPhone) {
        return PhoneNumber.of(recipientPhone).value();
    }

    private static @Nullable String normalizeNote(@Nullable String deliveryNote) {
        return optional(deliveryNote, MAX_DELIVERY_NOTE_LENGTH, "delivery note");
    }

    private static @Nullable String optionalStreet(@Nullable String street) {
        return optional(street, MAX_STREET_LENGTH, "street");
    }

    private static @Nullable String optionalNeighborhood(@Nullable String neighborhood) {
        return optional(neighborhood, MAX_NEIGHBORHOOD_LENGTH, "neighborhood");
    }

    private static @Nullable String optionalCity(@Nullable String city) {
        return optional(city, MAX_CITY_LENGTH, "city");
    }

    private static @Nullable String optionalBuildingDetails(@Nullable String buildingDetails) {
        return optional(buildingDetails, MAX_BUILDING_DETAILS_LENGTH, "building details");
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
