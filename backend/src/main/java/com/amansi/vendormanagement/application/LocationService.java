package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.domain.Business;
import com.amansi.vendormanagement.domain.BusinessRepository;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.OpeningHours;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Clock;
import java.util.List;
import java.util.UUID;

@Service
public class LocationService {

    private final LocationRepository locationRepository;
    private final BusinessRepository businessRepository;
    private final Clock clock;

    public LocationService(LocationRepository locationRepository, BusinessRepository businessRepository, Clock clock) {
        this.locationRepository = locationRepository;
        this.businessRepository = businessRepository;
        this.clock = clock;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public Location create(
            TenantId businessId, String name, String address, String city, String province, GeoPoint geoPoint,
            int deliveryRadiusMeters, OpeningHours openingHours) {
        var location = Location.create(
            businessId, name, address, city, province, geoPoint, deliveryRadiusMeters, openingHours, clock.instant());
        locationRepository.save(location);
        return location;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public Location updateDetails(
            UUID locationId, String name, String address, String city, String province, GeoPoint geoPoint,
            int deliveryRadiusMeters) {
        var location = findOrThrow(locationId);
        location.updateDetails(name, address, city, province, geoPoint, deliveryRadiusMeters);
        locationRepository.save(location);
        return location;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public Location changeOpeningHours(UUID locationId, OpeningHours openingHours) {
        var location = findOrThrow(locationId);
        location.changeOpeningHours(openingHours);
        locationRepository.save(location);
        return location;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public Location changeBookingCapacity(UUID locationId, int capacityPerSlot) {
        var location = findOrThrow(locationId);
        location.changeBookingCapacity(capacityPerSlot);
        locationRepository.save(location);
        return location;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public void open(UUID locationId) {
        var location = findOrThrow(locationId);
        var business = findBusinessOrThrow(location.businessId());
        location.open(clock.instant(), business.isActive());
        locationRepository.save(location);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public void close(UUID locationId) {
        var location = findOrThrow(locationId);
        location.close(clock.instant());
        locationRepository.save(location);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public void markTemporarilyUnavailable(UUID locationId) {
        var location = findOrThrow(locationId);
        location.markTemporarilyUnavailable(clock.instant());
        locationRepository.save(location);
    }

    @Transactional
    @TenantScoped
    public boolean canAcceptOrders(UUID locationId) {
        var location = findOrThrow(locationId);
        var business = findBusinessOrThrow(location.businessId());
        return location.canAcceptOrders(business.isActive());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_READ)
    public List<Location> listForBusiness(TenantId businessId) {
        return locationRepository.findByBusinessId(businessId);
    }

    private Location findOrThrow(UUID locationId) {
        return locationRepository.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }

    private Business findBusinessOrThrow(TenantId businessId) {
        return businessRepository.findById(businessId)
            .orElseThrow(() -> new ResourceNotFoundException("business not found: " + businessId.value()));
    }
}
