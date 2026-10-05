package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.LocationRepository;
import org.springframework.modulith.NamedInterface;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.UUID;

@NamedInterface
@Service
public class PickupLocationQueryService {

    private final LocationRepository locations;
    private final BusinessRepository businesses;

    public PickupLocationQueryService(LocationRepository locations, BusinessRepository businesses) {
        this.locations = locations;
        this.businesses = businesses;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    public PickupLocation ofOwnLocation(UUID locationId) {
        var location = locations.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
        var business = businesses.findById(location.businessId())
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + location.businessId()));
        return new PickupLocation(
            business.displayName(), location.address() + ", " + location.city(),
            business.businessPhoneNumber().value(), location.geoPoint());
    }
}
