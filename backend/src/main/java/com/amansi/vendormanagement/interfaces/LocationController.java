package com.amansi.vendormanagement.interfaces;

import com.amansi.platform.tenancy.MissingTenantContextException;
import com.amansi.platform.tenancy.TenantContext;
import com.amansi.sharedkernel.GeoPoint;
import com.amansi.sharedkernel.TenantId;
import com.amansi.vendormanagement.application.LocationService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.UUID;

@RestController
@RequestMapping("/api/v1/vendor/locations")
public class LocationController {

    private final LocationService service;

    public LocationController(LocationService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public LocationResponse create(@Valid @RequestBody CreateLocationRequest request) {
        var businessId = currentBusinessId();
        var location = service.create(
            businessId, request.name(), request.address(), request.city(), request.province(),
            GeoPoint.of(request.latitude(), request.longitude()), request.deliveryRadiusMeters(),
            request.toOpeningHours());
        return LocationResponse.from(location);
    }

    @GetMapping
    public List<LocationResponse> list() {
        return service.listForBusiness(currentBusinessId()).stream().map(LocationResponse::from).toList();
    }

    @PutMapping("/{locationId}")
    public LocationResponse update(@PathVariable UUID locationId, @Valid @RequestBody UpdateLocationRequest request) {
        return LocationResponse.from(service.updateDetails(
            locationId, request.name(), request.address(), request.city(), request.province(),
            GeoPoint.of(request.latitude(), request.longitude()), request.deliveryRadiusMeters()));
    }

    @PutMapping("/{locationId}/opening-hours")
    public LocationResponse changeOpeningHours(
            @PathVariable UUID locationId, @Valid @RequestBody UpdateOpeningHoursRequest request) {
        return LocationResponse.from(service.changeOpeningHours(locationId, request.toOpeningHours()));
    }

    @PutMapping("/{locationId}/booking-capacity")
    public LocationResponse changeBookingCapacity(
            @PathVariable UUID locationId, @Valid @RequestBody UpdateBookingCapacityRequest request) {
        return LocationResponse.from(service.changeBookingCapacity(locationId, request.capacityPerSlot()));
    }

    @PostMapping("/{locationId}/open")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void open(@PathVariable UUID locationId) {
        service.open(locationId);
    }

    @PostMapping("/{locationId}/close")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void close(@PathVariable UUID locationId) {
        service.close(locationId);
    }

    @PostMapping("/{locationId}/temporarily-unavailable")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void markTemporarilyUnavailable(@PathVariable UUID locationId) {
        service.markTemporarilyUnavailable(locationId);
    }

    private TenantId currentBusinessId() {
        return TenantContext.current().orElseThrow(MissingTenantContextException::new);
    }
}
