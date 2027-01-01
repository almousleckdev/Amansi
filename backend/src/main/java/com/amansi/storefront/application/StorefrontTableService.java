package com.amansi.storefront.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.ScannedTableQuery;
import com.amansi.vendormanagement.application.StorefrontLocationQueryService;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
public class StorefrontTableService {

    private final ScannedTableQuery tables;
    private final StorefrontLocationQueryService locations;
    private final StorefrontService storefront;

    public StorefrontTableService(
            ScannedTableQuery tables, StorefrontLocationQueryService locations, StorefrontService storefront) {
        this.tables = tables;
        this.locations = locations;
        this.storefront = storefront;
    }

    public StorefrontTable of(String code) {
        return tables.find(code)
            .flatMap(table -> locations.find(table.locationId(), null)
                .map(location -> new StorefrontTable(
                    table.number(), table.seats(), table.takesOrders(), storefront.described(List.of(location)).getFirst())))
            .orElseThrow(() -> new ResourceNotFoundException("this table code does not work"));
    }
}
