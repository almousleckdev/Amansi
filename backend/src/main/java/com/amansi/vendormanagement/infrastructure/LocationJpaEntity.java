package com.amansi.vendormanagement.infrastructure;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.Table;

import java.time.Instant;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

@Entity
@Table(name = "location", schema = "vendormanagement")
public class LocationJpaEntity {

    @Id
    private UUID id;

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @Column(name = "name", nullable = false)
    private String name;

    @Column(name = "address", nullable = false)
    private String address;

    @Column(name = "city", nullable = false)
    private String city;

    @Column(name = "province", nullable = false)
    private String province;

    @Column(name = "latitude", nullable = false)
    private double latitude;

    @Column(name = "longitude", nullable = false)
    private double longitude;

    @Column(name = "status", nullable = false)
    private String status;

    @Column(name = "delivery_radius_meters", nullable = false)
    private int deliveryRadiusMeters;

    @Column(name = "booking_capacity_per_slot", nullable = false)
    private int bookingCapacityPerSlot;

    @Column(name = "created_at", nullable = false)
    private Instant createdAt;

    @ElementCollection(fetch = FetchType.EAGER)
    @CollectionTable(
        name = "location_opening_hours", schema = "vendormanagement",
        joinColumns = @JoinColumn(name = "location_id"))
    private List<OpeningHoursEntry> openingHours = new ArrayList<>();

    protected LocationJpaEntity() {
    }

    public LocationJpaEntity(
            UUID id, UUID businessId, String name, String address, String city, String province, double latitude,
            double longitude, String status, int deliveryRadiusMeters, List<OpeningHoursEntry> openingHours,
            int bookingCapacityPerSlot, Instant createdAt) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.address = address;
        this.city = city;
        this.province = province;
        this.latitude = latitude;
        this.longitude = longitude;
        this.status = status;
        this.deliveryRadiusMeters = deliveryRadiusMeters;
        this.openingHours = new ArrayList<>(openingHours);
        this.bookingCapacityPerSlot = bookingCapacityPerSlot;
        this.createdAt = createdAt;
    }

    public UUID getId() { return id; }
    public UUID getBusinessId() { return businessId; }
    public String getName() { return name; }
    public String getAddress() { return address; }
    public List<OpeningHoursEntry> getOpeningHours() { return openingHours; }
    public String getCity() { return city; }
    public String getProvince() { return province; }
    public double getLatitude() { return latitude; }
    public double getLongitude() { return longitude; }
    public String getStatus() { return status; }
    public int getDeliveryRadiusMeters() { return deliveryRadiusMeters; }
    public int getBookingCapacityPerSlot() { return bookingCapacityPerSlot; }
    public Instant getCreatedAt() { return createdAt; }

    public void setStatus(String status) { this.status = status; }
    public void setBookingCapacityPerSlot(int capacity) { this.bookingCapacityPerSlot = capacity; }

    public void updateDetails(
            String name, String address, String city, String province, double latitude, double longitude,
            int deliveryRadiusMeters) {
        this.name = name;
        this.address = address;
        this.city = city;
        this.province = province;
        this.latitude = latitude;
        this.longitude = longitude;
        this.deliveryRadiusMeters = deliveryRadiusMeters;
    }

    public void replaceOpeningHours(List<OpeningHoursEntry> entries) {
        openingHours.clear();
        openingHours.addAll(entries);
    }
}
