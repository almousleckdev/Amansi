package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.DiningTable;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.TableServiceRepository;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Map;
import java.util.UUID;

@Service
public class TableOrderingSettingsService {

    private final TableServiceRepository service;
    private final LocationRepository locations;
    private final DiningTableRepository tables;

    public TableOrderingSettingsService(
            TableServiceRepository service, LocationRepository locations, DiningTableRepository tables) {
        this.service = service;
        this.locations = locations;
        this.tables = tables;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_READ)
    public boolean isEnabled(UUID locationId) {
        return service.isOrderingEnabled(ownLocation(locationId).id()) && hasTableInUse(locationId);
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public boolean change(UUID locationId, boolean enabled) {
        var location = ownLocation(locationId);
        if (enabled && !hasTableInUse(locationId)) {
            throw new ConflictException("add a table before taking orders at the table", "TABLES_REQUIRED", Map.of());
        }
        service.setOrderingEnabled(location, enabled);
        return enabled;
    }

    private boolean hasTableInUse(UUID locationId) {
        return tables.findByLocation(locationId).stream().anyMatch(DiningTable::active);
    }

    private Location ownLocation(UUID locationId) {
        return locations.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }
}
