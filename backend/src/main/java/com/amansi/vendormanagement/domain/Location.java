package com.amansi.vendormanagement.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;

import java.time.Instant;
import java.util.UUID;

public class Location {

    public static final int MAX_BOOKING_CAPACITY = 500;

    private final UUID id;
    private final TenantId businessId;
    private String name;
    private String address;
    private String city;
    private String province;
    private GeoPoint geoPoint;
    private LocationStatus status;
    private int deliveryRadiusMeters;
    private OpeningHours openingHours;
    private int bookingCapacityPerSlot;
    private final Instant createdAt;

    private Location(
            UUID id, TenantId businessId, String name, String address, String city, String province,
            GeoPoint geoPoint, LocationStatus status, int deliveryRadiusMeters, OpeningHours openingHours,
            int bookingCapacityPerSlot, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.address = address;
        this.city = city;
        this.province = province;
        this.geoPoint = geoPoint;
        this.status = status;
        this.deliveryRadiusMeters = deliveryRadiusMeters;
        this.openingHours = openingHours;
        this.bookingCapacityPerSlot = bookingCapacityPerSlot;
        this.createdAt = createdAt;
    }

    public static Location create(
            TenantId businessId, String name, String address, String city, String province, GeoPoint geoPoint,
            int deliveryRadiusMeters, OpeningHours openingHours, Instant now) {
        return new Location(UUID.randomUUID(), businessId, name, address, city, province, geoPoint,
            LocationStatus.CLOSED, deliveryRadiusMeters, openingHours, 0, now);
    }

    public static Location reconstitute(
            UUID id, TenantId businessId, String name, String address, String city, String province,
            GeoPoint geoPoint, LocationStatus status, int deliveryRadiusMeters, OpeningHours openingHours,
            int bookingCapacityPerSlot, Instant createdAt) {
        return new Location(
            id, businessId, name, address, city, province, geoPoint, status, deliveryRadiusMeters, openingHours,
            bookingCapacityPerSlot, createdAt);
    }

    public void updateDetails(
            String name, String address, String city, String province, GeoPoint geoPoint, int deliveryRadiusMeters) {
        if (name == null || name.isBlank()) {
            throw new IllegalArgumentException("location name must not be blank");
        }
        if (deliveryRadiusMeters <= 0) {
            throw new IllegalArgumentException("delivery radius must be positive");
        }
        this.name = name.trim();
        this.address = address;
        this.city = city;
        this.province = province;
        this.geoPoint = geoPoint;
        this.deliveryRadiusMeters = deliveryRadiusMeters;
    }

    public void changeOpeningHours(OpeningHours openingHours) {
        this.openingHours = openingHours;
    }

    public void changeBookingCapacity(int capacityPerSlot) {
        if (capacityPerSlot < 0 || capacityPerSlot > MAX_BOOKING_CAPACITY) {
            throw new IllegalArgumentException("booking capacity must be between 0 and " + MAX_BOOKING_CAPACITY);
        }
        this.bookingCapacityPerSlot = capacityPerSlot;
    }

    public boolean takesBookings() {
        return bookingCapacityPerSlot > 0;
    }

    public void open(Instant now, boolean businessIsActive) {
        if (!businessIsActive) {
            throw new DomainException("cannot open a location while its business is not ACTIVE");
        }
        this.status = LocationStatus.OPEN;
    }

    public void close(Instant now) {
        this.status = LocationStatus.CLOSED;
    }

    public void markTemporarilyUnavailable(Instant now) {
        if (status != LocationStatus.OPEN) {
            throw new IllegalStateException("cannot mark a location temporarily unavailable from status " + status);
        }
        this.status = LocationStatus.TEMPORARILY_UNAVAILABLE;
    }

    public boolean canAcceptOrders(boolean businessIsActive) {
        return status == LocationStatus.OPEN && businessIsActive;
    }

    public UUID id() {
        return id;
    }

    public TenantId businessId() {
        return businessId;
    }

    public String name() {
        return name;
    }

    public String address() {
        return address;
    }

    public OpeningHours openingHours() {
        return openingHours;
    }

    public int bookingCapacityPerSlot() {
        return bookingCapacityPerSlot;
    }

    public String city() {
        return city;
    }

    public String province() {
        return province;
    }

    public GeoPoint geoPoint() {
        return geoPoint;
    }

    public LocationStatus status() {
        return status;
    }

    public int deliveryRadiusMeters() {
        return deliveryRadiusMeters;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
