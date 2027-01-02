package com.amansi.cartordering.application;

import com.amansi.cartordering.domain.TableCompanySystemRepository;
import com.amansi.cartordering.domain.TableJoinRequest;
import com.amansi.cartordering.domain.TableOrderSystemRepository;
import com.amansi.cartordering.domain.TableVisit;
import com.amansi.platform.api.ConflictException;
import com.amansi.platform.api.ResourceNotFoundException;
import com.amansi.vendormanagement.application.ScannedTableQuery;
import org.springframework.stereotype.Service;

import java.time.Clock;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;

@Service
public class TableJoinService {

    private final ScannedTableQuery tables;
    private final TableCompanySystemRepository system;
    private final TableJoinTransactions transactions;
    private final TableOrderSystemRepository visits;
    private final Clock clock;

    public TableJoinService(
            ScannedTableQuery tables, TableCompanySystemRepository system, TableJoinTransactions transactions,
            TableOrderSystemRepository visits, Clock clock) {
        this.tables = tables;
        this.system = system;
        this.transactions = transactions;
        this.visits = visits;
        this.clock = clock;
    }

    public TableSeat seatAt(UUID customerId, String code) {
        return visitAt(code).map(visit -> transactions.seat(customerId, visit)).orElse(TableSeat.FREE);
    }

    public TableJoinRequest ask(UUID customerId, String code) {
        var visit = visitAt(code)
            .orElseThrow(() -> new ConflictException("nobody is at this table", "TABLE_IS_FREE", Map.of()));
        return transactions.ask(customerId, visit, system.presentCustomers(visit.id()));
    }

    public TableJoinRequest request(UUID customerId, UUID requestId) {
        return transactions.request(customerId, requestId);
    }

    public void withdraw(UUID customerId, UUID requestId) {
        transactions.withdraw(customerId, requestId);
    }

    private Optional<TableVisit> visitAt(String code) {
        var table = tables.find(code).orElseThrow(() -> new ResourceNotFoundException("this table code does not work"));
        visits.closeVisitWithoutOrders(table.tableId(), clock.instant());
        return system.openVisitAt(table.tableId());
    }
}
