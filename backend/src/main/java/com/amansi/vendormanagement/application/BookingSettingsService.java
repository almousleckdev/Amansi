package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.BookingSettings;
import com.amansi.vendormanagement.domain.BookingSettingsRepository;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.time.Duration;
import java.time.LocalDate;
import java.util.List;
import java.util.UUID;

@Service
public class BookingSettingsService {

    private final BookingSettingsRepository repository;
    private final LocationRepository locations;
    private final Clock clock;

    public BookingSettingsService(BookingSettingsRepository repository, LocationRepository locations, Clock clock) {
        this.repository = repository;
        this.locations = locations;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_READ)
    public BookingSettings get(UUID locationId) {
        return repository.findByLocation(ownLocation(locationId).id());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public BookingSettings change(
            UUID locationId, boolean acceptsBookings, Duration visit, Duration minNotice, int largestParty,
            List<LocalDate> closedDays) {
        var settings = BookingSettings.chosenOn(
            today(), acceptsBookings, visit, minNotice, largestParty, closedDays);
        repository.save(ownLocation(locationId), settings);
        return settings;
    }

    public LocalDate today() {
        return LocalDate.ofInstant(clock.instant(), OperatingZone.MALI);
    }

    private Location ownLocation(UUID locationId) {
        return locations.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }
}
