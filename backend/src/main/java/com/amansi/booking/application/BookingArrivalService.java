package com.amansi.booking.application;

import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.ScannedTableQuery;
import org.springframework.stereotype.Service;

import java.util.UUID;

@Service
public class BookingArrivalService {

    private final ScannedTableQuery tables;
    private final BookingTransactions transactions;

    public BookingArrivalService(ScannedTableQuery tables, BookingTransactions transactions) {
        this.tables = tables;
        this.transactions = transactions;
    }

    public BookingArrival arrive(UUID customerId, String tableCode) {
        var table = tables.find(tableCode)
            .orElseThrow(() -> new ResourceNotFoundException("this table code does not work"));
        return transactions.arrive(customerId, table.locationId(), table.tableId());
    }
}
