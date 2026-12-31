package com.amansi.vendormanagement.application;

import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.DiningTable;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.PublicLocationSnapshot;
import org.jspecify.annotations.Nullable;
import org.springframework.modulith.NamedInterface;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
public final class BookableLocation {

    private static final Duration LAST_ARRIVAL_BEFORE_CLOSING = Duration.ofHours(1);

    private final UUID id;
    private final UUID businessId;
    private final String name;
    private final String businessDisplayName;
    private final LocationSeating seating;
    private final @Nullable OpeningHours openingHours;
    private final BookingSettings settings;

    private BookableLocation(
            UUID id, UUID businessId, String name, String businessDisplayName, LocationSeating seating,
            @Nullable OpeningHours openingHours, BookingSettings settings) {
        this.id = id;
        this.businessId = businessId;
        this.name = name;
        this.businessDisplayName = businessDisplayName;
        this.seating = seating;
        this.openingHours = openingHours;
        this.settings = settings;
    }

    static BookableLocation of(
            PublicLocationSnapshot snapshot, BookingSettings settings, List<DiningTable> tables) {
        return new BookableLocation(
            snapshot.id(), snapshot.businessId(), snapshot.name(), snapshot.businessDisplayName(),
            LocationSeating.of(snapshot.bookingCapacityPerSlot(), tables), snapshot.openingHours(), settings);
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

    public LocationSeating seating() {
        return seating;
    }

    public boolean takesBookings() {
        return settings.acceptsBookings() && seating.canSeatGuests();
    }

    public ZoneId zone() {
        return BookingLocationQueryService.operatingZone();
    }

    public Duration visit() {
        return settings.visit();
    }

    public Duration minNotice() {
        return settings.minNotice();
    }

    public int largestParty() {
        return settings.largestParty();
    }

    public boolean welcomesArrivalAt(Instant moment) {
        return serviceDayOfArrivalAt(moment).filter(day -> !settings.isClosedOn(day)).isPresent();
    }

    public boolean isOpenForArrivalAt(Instant moment) {
        return serviceDayOfArrivalAt(moment).isPresent();
    }

    private Optional<LocalDate> serviceDayOfArrivalAt(Instant moment) {
        if (openingHours == null
                || !openingHours.isOpenAt(moment.plus(LAST_ARRIVAL_BEFORE_CLOSING).minusNanos(1), OperatingZone.MALI)) {
            return Optional.empty();
        }
        return openingHours.serviceDayAt(moment, OperatingZone.MALI);
    }
}
