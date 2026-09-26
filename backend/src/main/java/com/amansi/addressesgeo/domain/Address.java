package com.amansi.addressesgeo.domain;

import com.amansi.sharedkernel.GeoPoint;
import org.jspecify.annotations.Nullable;

import java.time.Instant;
import java.util.UUID;

public class Address {

    public static final int MAX_LABEL_LENGTH = 50;
    public static final int MIN_LANDMARK_LENGTH = 3;
    public static final int MAX_LANDMARK_LENGTH = 200;
    public static final int MAX_DELIVERY_NOTE_LENGTH = 200;

    private final UUID id;
    private final UUID customerId;
    private String label;
    private GeoPoint pin;
    private String landmark;
    private @Nullable String deliveryNote;
    private boolean isDefault;
    private final Instant createdAt;
    private Instant updatedAt;

    private Address(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant createdAt, Instant updatedAt) {
        this.id = id;
        this.customerId = customerId;
        this.label = label;
        this.pin = pin;
        this.landmark = landmark;
        this.deliveryNote = deliveryNote;
        this.isDefault = isDefault;
        this.createdAt = createdAt;
        this.updatedAt = updatedAt;
    }

    public static Address create(
            UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant now) {
        return new Address(
            UUID.randomUUID(), customerId, requireLabel(label), requireFinite(pin), requireLandmark(landmark),
            normalizeNote(deliveryNote), isDefault, now, now);
    }

    public static Address reconstitute(
            UUID id, UUID customerId, String label, GeoPoint pin, String landmark, @Nullable String deliveryNote,
            boolean isDefault, Instant createdAt, Instant updatedAt) {
        return new Address(id, customerId, label, pin, landmark, deliveryNote, isDefault, createdAt, updatedAt);
    }

    public void edit(String label, GeoPoint pin, String landmark, @Nullable String deliveryNote, Instant now) {
        var checkedLabel = requireLabel(label);
        var checkedPin = requireFinite(pin);
        var checkedLandmark = requireLandmark(landmark);
        var checkedNote = normalizeNote(deliveryNote);
        this.label = checkedLabel;
        this.pin = checkedPin;
        this.landmark = checkedLandmark;
        this.deliveryNote = checkedNote;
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

    private static @Nullable String normalizeNote(@Nullable String deliveryNote) {
        if (deliveryNote == null) {
            return null;
        }
        var trimmed = deliveryNote.trim();
        if (trimmed.isEmpty()) {
            return null;
        }
        if (trimmed.length() > MAX_DELIVERY_NOTE_LENGTH) {
            throw new IllegalArgumentException("delivery note must be at most " + MAX_DELIVERY_NOTE_LENGTH + " characters");
        }
        return trimmed;
    }
}
