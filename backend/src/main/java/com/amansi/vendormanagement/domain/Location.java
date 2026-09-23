package com.amansi.vendormanagement.domain;

import com.amansi.platform.api.DomainException;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;

import java.time.Instant;
import java.util.UUID;

public class Location {

    private final UUID id;
    private final TenantId businessId;
    private String name;
    private GeoPoint geoPoint;
    private LocationStatus status;
    private int deliveryRadiusMeters;
    private final Instant createdAt;

    private Location(
            UUID id, TenantId businessId, String name, GeoPoint geoPoint, LocationStatus status,
            int deliveryRadiusMeters, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.geoPoint = geoPoint;
        this.status = status;
        this.deliveryRadiusMeters = deliveryRadiusMeters;
        this.createdAt = createdAt;
    }

    public static Location create(TenantId businessId, String name, GeoPoint geoPoint, int deliveryRadiusMeters, Instant now) {
        return new Location(UUID.randomUUID(), businessId, name, geoPoint, LocationStatus.CLOSED,
            deliveryRadiusMeters, now);
    }

    public static Location reconstitute(
            UUID id, TenantId businessId, String name, GeoPoint geoPoint, LocationStatus status,
            int deliveryRadiusMeters, Instant createdAt) {
        return new Location(id, businessId, name, geoPoint, status, deliveryRadiusMeters, createdAt);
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
