package com.amansi.vendormanagement.application;

import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.platform.tenancy.TenantScoped;
import com.amansi.vendormanagement.domain.DiningTable;
import com.amansi.vendormanagement.domain.DiningTableRepository;
import com.amansi.vendormanagement.domain.FirstTables;
import com.amansi.vendormanagement.domain.Location;
import com.amansi.vendormanagement.domain.LocationRepository;
import com.amansi.vendormanagement.domain.TableRange;
import com.amansi.vendormanagement.domain.VendorPermission;
import org.jspecify.annotations.Nullable;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.dao.DuplicateKeyException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
public class DiningTableService {

    private final DiningTableRepository repository;
    private final LocationRepository locations;
    private final ApplicationEventPublisher events;

    public DiningTableService(
            DiningTableRepository repository, LocationRepository locations, ApplicationEventPublisher events) {
        this.repository = repository;
        this.locations = locations;
        this.events = events;
    }

    @Transactional(readOnly = true)
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_READ)
    public List<DiningTable> list(UUID locationId) {
        return repository.findByLocation(ownLocation(locationId).id());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public List<DiningTable> start(UUID locationId, FirstTables firstTables) {
        var location = ownLocation(locationId);
        if (!repository.findByLocation(locationId).isEmpty()) {
            throw new ConflictException("this location already has tables", "TABLES_ALREADY_STARTED", Map.of());
        }
        var tables = firstTables.at(location);
        keepingNumbersUnique(() -> repository.insert(tables));
        return tables;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public DiningTable add(UUID locationId, int number, int seats, @Nullable String area) {
        var table = DiningTable.at(ownLocation(locationId), number, seats, area);
        keepingNumbersUnique(() -> repository.insert(List.of(table)));
        return table;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public List<DiningTable> addRange(UUID locationId, TableRange range) {
        var location = ownLocation(locationId);
        var numbersInUse = repository.findByLocation(locationId).stream()
            .filter(DiningTable::active).map(DiningTable::number).collect(Collectors.toSet());
        var tables = range.newTablesAt(location, numbersInUse);
        if (tables.isEmpty()) {
            throw new ConflictException("every number is already used", "TABLE_NUMBERS_TAKEN", Map.of());
        }
        keepingNumbersUnique(() -> repository.insert(tables));
        return tables;
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public DiningTable replaceCode(UUID locationId, UUID tableId) {
        return save(ownTable(locationId, tableId).withNewCode());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public DiningTable change(UUID locationId, UUID tableId, int number, int seats, @Nullable String area) {
        return save(ownTable(locationId, tableId).changedTo(number, seats, area));
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public DiningTable switchOn(UUID locationId, UUID tableId) {
        return save(ownTable(locationId, tableId).switchedOn());
    }

    @Transactional
    @TenantScoped
    @RequiresVendorPermission(VendorPermission.LOCATION_MANAGE)
    public DiningTable switchOff(UUID locationId, UUID tableId) {
        var table = ownTable(locationId, tableId);
        events.publishEvent(new DiningTableSwitchOffRequested(locationId, tableId));
        return save(table.switchedOff());
    }

    private DiningTable save(DiningTable table) {
        keepingNumbersUnique(() -> repository.update(table));
        return table;
    }

    private static void keepingNumbersUnique(Runnable write) {
        try {
            write.run();
        } catch (DuplicateKeyException duplicate) {
            throw new ConflictException("another table already has this number", "TABLE_NUMBER_TAKEN", Map.of());
        }
    }

    private DiningTable ownTable(UUID locationId, UUID tableId) {
        return repository.findById(ownLocation(locationId).id(), tableId)
            .orElseThrow(() -> new ResourceNotFoundException("table not found: " + tableId));
    }

    private Location ownLocation(UUID locationId) {
        return locations.findById(locationId)
            .orElseThrow(() -> new ResourceNotFoundException("location not found: " + locationId));
    }
}
