package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import java.time.Instant;
import java.time.ZoneId;
import java.util.UUID;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

@NamedInterface
public final class BookableLocation {

    private final UUID id;
    private final UUID businessId;
    private final String name;
    private final String businessDisplayName;
    private final int capacityPerSlot;
    private final @Nullable OpeningHours openingHours;

    private BookableLocation(
            UUID id, UUID businessId, String name, String businessDisplayName, int capacityPerSlot,
            @Nullable OpeningHours openingHours) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.businessDisplayName = businessDisplayName;
        this.capacityPerSlot = capacityPerSlot;
        this.openingHours = openingHours;
    }

    static BookableLocation of(PublicLocationSnapshot snapshot) {
        return new BookableLocation(
            snapshot.id(), snapshot.businessId(), snapshot.name(), snapshot.businessDisplayName(),
            snapshot.bookingCapacityPerSlot(), snapshot.openingHours());
    }

    public UUID id() {
        return id;
    }

    public UUID businessId() {
        return businessId;
    }

    public String name() {
        return name;
    }

    public String businessDisplayName() {
        return businessDisplayName;
    }

    public int capacityPerSlot() {
        return capacityPerSlot;
    }

    public boolean takesBookings() {
        return capacityPerSlot > 0;
    }

    public ZoneId zone() {
        return BookingLocationQueryService.operatingZone();
    }

    public boolean isOpenAt(Instant moment) {
        return openingHours != null && openingHours.isOpenAt(moment, OperatingZone.MALI);
    }
}
