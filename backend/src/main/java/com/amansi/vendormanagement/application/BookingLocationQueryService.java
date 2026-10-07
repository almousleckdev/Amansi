package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.StorefrontRead;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OperatingZone;
import com.amansi.vendormanagement.domain.PublicLocationReader;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.ZoneId;
import java.util.Optional;
import java.util.UUID;

@NamedInterface
@Service
public class BookingLocationQueryService {

    private final PublicLocationReader reader;
    private final LocationRepository locationRepository;

    public BookingLocationQueryService(PublicLocationReader reader, LocationRepository locationRepository) {
        this.reader = reader;
        this.locationRepository = locationRepository;
    }

    public static ZoneId operatingZone() {
        return OperatingZone.MALI;
    }

    @Transactional(readOnly = true)
    @StorefrontRead
    public Optional<BookableLocation> find(UUID locationId) {
        return reader.findById(locationId, null).map(BookableLocation::of);
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public int capacityOfOwnLocation(UUID locationId) {
        return locationRepository.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId))
            .bookingCapacityPerSlot();
    }

}
