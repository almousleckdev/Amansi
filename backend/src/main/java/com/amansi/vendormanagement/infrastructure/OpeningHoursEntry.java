package com.amansi.vendormanagement.infrastructure;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;

import java.time.LocalTime;
import java.util.UUID;

@Embeddable
public class OpeningHoursEntry {

    @Column(name = "business_id", nullable = false)
    private UUID businessId;

    @Column(name = "day_of_week", nullable = false)
    private String dayOfWeek;

    @Column(name = "opens_at", nullable = false)
    private LocalTime opensAt;

    @Column(name = "closes_at", nullable = false)
    private LocalTime closesAt;

    protected OpeningHoursEntry() {
    }

    public OpeningHoursEntry(UUID businessId, String dayOfWeek, LocalTime opensAt, LocalTime closesAt) {
        this.businessId = businessId;
        this.dayOfWeek = dayOfWeek;
        this.opensAt = opensAt;
        this.closesAt = closesAt;
    }

    public String getDayOfWeek() { return dayOfWeek; }
    public LocalTime getOpensAt() { return opensAt; }
    public LocalTime getClosesAt() { return closesAt; }
}
