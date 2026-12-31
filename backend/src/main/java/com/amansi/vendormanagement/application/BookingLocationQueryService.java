package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.BookingSettingsRepository;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.ZoneId;
import java.util.Collection;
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
    private final BookingSettingsRepository settings;
    private final DiningTableRepository tables;

    public BookingLocationQueryService(
            PublicLocationReader reader, LocationRepository locationRepository, BookingSettingsRepository settings,
            DiningTableRepository tables) {
        this.reader = reader;
        this.locationRepository = locationRepository;
        this.settings = settings;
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
            .map(snapshot -> BookableLocation.of(
                snapshot, settings.findByLocation(snapshot.id()), tables.findByLocation(snapshot.id())));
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
        return tables.findAll(tableIds).stream().map(BookableTable::of)
            .collect(Collectors.toMap(BookableTable::id, Function.identity()));
    }
}
