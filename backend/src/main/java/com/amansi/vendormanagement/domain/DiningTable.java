package com.amansi.vendormanagement.domain;

import org.jspecify.annotations.Nullable;

import java.util.UUID;

public record DiningTable(
    UUID id, UUID businessId, UUID locationId, int number, int seats, @Nullable String area, boolean active) {

    public static final int LARGEST_NUMBER = 999;
    public static final int MOST_SEATS = 20;
    public static final int LONGEST_AREA = 40;

    public DiningTable {
        if (number < 1 || number > LARGEST_NUMBER) {
            throw new IllegalArgumentException("a table number is 1 to " + LARGEST_NUMBER);
        }
        if (seats < 1 || seats > MOST_SEATS) {
            throw new IllegalArgumentException("a table has 1 to " + MOST_SEATS + " seats");
        }
        area = area == null || area.isBlank() ? null : area.trim();
        if (area != null && area.length() > LONGEST_AREA) {
            throw new IllegalArgumentException("an area name has at most " + LONGEST_AREA + " characters");
        }
    }

    public static DiningTable at(Location location, int number, int seats, @Nullable String area) {
        return new DiningTable(UUID.randomUUID(), location.businessId().value(), location.id(), number, seats, area, true);
    }

    public DiningTable changedTo(int number, int seats, @Nullable String area) {
        return new DiningTable(id, businessId, locationId, number, seats, area, active);
    }

    public DiningTable switchedOn() {
        return new DiningTable(id, businessId, locationId, number, seats, area, true);
    }

    public DiningTable switchedOff() {
        return new DiningTable(id, businessId, locationId, number, seats, area, false);
    }
}
