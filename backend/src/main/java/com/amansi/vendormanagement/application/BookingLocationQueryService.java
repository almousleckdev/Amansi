package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.ZoneId;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;

@NamedInterface
@Service
public class BookingLocationQueryService {

    private final PublicLocationReader reader;
    private final LocationRepository locationRepository;
    private final BookableLocations bookable;
    private final DiningTableRepository tables;

    public BookingLocationQueryService(
            PublicLocationReader reader, LocationRepository locationRepository, BookableLocations bookable,
            DiningTableRepository tables) {
        this.reader = reader;
        this.locationRepository = locationRepository;
        this.bookable = bookable;
        this.tables = tables;
    }

    public static ZoneId operatingZone() {
        return OperatingZone.MALI;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<BookableLocation> find(UUID locationId) {
        return read(locationId);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Optional<BookableLocation> findOwn(UUID locationId) {
        return read(locationId);
    }

    private Optional<BookableLocation> read(UUID locationId) {
        return reader.findById(locationId, null)
            .map(snapshot -> bookable.of(List.of(snapshot)).get(snapshot.id()));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public LocationSeating seatingOfOwnLocation(UUID locationId) {
        var location = locationRepository.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        return LocationSeating.of(location.bookingCapacityPerSlot(), tables.findByLocation(locationId));
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public Map<UUID, BookableTable> ownTables(Collection<UUID> tableIds) {
        return byId(tableIds);
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Map<UUID, BookableTable> tablesShownToGuests(Collection<UUID> tableIds) {
        return byId(tableIds);
    }

    private Map<UUID, BookableTable> byId(Collection<UUID> tableIds) {
        return tables.findAll(tableIds).stream().map(BookableTable::of)
            .collect(Collectors.toMap(BookableTable::id, Function.identity()));
    }
}
